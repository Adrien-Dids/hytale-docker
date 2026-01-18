#!/bin/bash

# --- 1. Definir archivos importantes (LISTA DE PROTECCIÓN) ---
# Estos son los archivos que NO queremos perder nunca.
# Protegemos tanto rutas en la raíz como dentro de Server/ por seguridad.
FILES_TO_SAVE=(
    "Server/configs.json"
    "Server/permissions.json"
    "Server/auth.enc"
    "configs.json"
    "permissions.json"
    "auth.enc"
)

# --- 2. Hash-based version checking ---
HASH_FILE="/hytale/data/.hytale_version_hash"
TEMP_ZIP="/hytale/data/update.zip"

echo "Checking for Hytale updates..."

# Télécharger la dernière version
if hytale-downloader -patchline pre-release -download-path "$TEMP_ZIP"; then
    if [ -f "$TEMP_ZIP" ]; then
        # Calculer le hash du fichier téléchargé
        NEW_HASH=$(sha256sum "$TEMP_ZIP" | cut -d' ' -f1)
        echo "Downloaded file hash: $NEW_HASH"
        
        # Vérifier si nous avons déjà ce hash
        if [ -f "$HASH_FILE" ]; then
            OLD_HASH=$(cat "$HASH_FILE")
            echo "Current version hash: $OLD_HASH"
            
            if [ "$NEW_HASH" == "$OLD_HASH" ]; then
                echo "✓ No update needed - already running latest version"
                rm "$TEMP_ZIP"
                SKIP_UPDATE=true
            else
                echo "✓ New version detected - updating..."
                SKIP_UPDATE=false
            fi
        else
            echo "✓ First installation detected - installing Hytale..."
            SKIP_UPDATE=false
        fi
        
        # Procéder à l'installation uniquement si nécessaire
        if [ "$SKIP_UPDATE" != "true" ]; then
            echo "Starting Smart Update process..."
            
            # PASO A: COPIA DE SEGURIDAD (Backup)
            echo "Backing up sensitive files..."
            mkdir -p /tmp/hytale_backup
            for file in "${FILES_TO_SAVE[@]}"; do
                if [ -f "$file" ]; then
                    # Guardamos el archivo manteniendo su estructura de carpetas
                    cp --parents "$file" /tmp/hytale_backup/
                    echo "Saved: $file"
                fi
            done

            # PASO B: ACTUALIZAR (Sobrescribir todo con la nueva versión)
            echo "Extracting game files..."
            unzip -o "$TEMP_ZIP" -d /hytale/data/
            
            # PASO C: RESTAURAR (Restore)
            echo "Restoring sensitive files..."
            if [ -d "/tmp/hytale_backup" ]; then
                cp -r /tmp/hytale_backup/* .
                rm -rf /tmp/hytale_backup
            fi
            
            # Guardar el nuevo hash
            echo "$NEW_HASH" > "$HASH_FILE"
            echo "✓ Version hash saved"
            
            # Limpieza del zip
            rm "$TEMP_ZIP"
        fi
    fi
else
    echo "Download failed or check skipped."
fi

# Crear directorio de logs
mkdir -p logs
touch logs/hytale.log

# --- Watchdog (Vigilante) ---
echo "Starting Watchdog..."
( tail -f -n0 logs/hytale.log | grep -q -E "java.lang.NullPointerException|Exception in thread" && echo "WATCHDOG: Crash detected! Killing server..." && kill 1 ) &

# --- Iniciar Servidor (Foreground + Pipe) ---
if [ -f "Server/HytaleServer.jar" ]; then
    echo "Starting Hytale Server..."
    
    # Arrancamos Java conectando la consola (exec) y guardando logs (tee)
    exec java -Xmx${RAM_MAX} -Xms${RAM_MIN} \
         -XX:AOTCache=Server/HytaleServer.aot \
         -jar Server/HytaleServer.jar \
         --assets Assets.zip \
         --bind 0.0.0.0:5520 \
         > >(tee -a logs/hytale.log) 2>&1

else
    echo "ERROR: HytaleServer.jar not found."
    sleep 300
fi