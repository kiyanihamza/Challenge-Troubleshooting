FROM ubuntu:22.04

# Configuration non interactive
ENV DEBIAN_FRONTEND=noninteractive

# Installation des paquets nécessaires
RUN apt-get update && apt-get install -y \
    systemd \
    systemd-sysv \
    nginx \
    vim \
    procps \
    iproute2 \
    curl \
    && apt-get clean

# 1. Création de la page d'authentification (HTML/CSS)
RUN echo '<!DOCTYPE html><html><head><meta charset="UTF-8"><title>Portail Lycée J. Baker</title><style>body { font-family: "Segoe UI", sans-serif; background: #1a1a2e; color: white; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }.login-card { background: #16213e; padding: 30px; border-radius: 15px; box-shadow: 0 10px 30px rgba(0,0,0,0.5); text-align: center; width: 350px; }h1 { color: #e94560; }input { display: block; width: 90%; margin: 15px auto; padding: 12px; border-radius: 8px; border: none; background: #0f3460; color: white; }button { background: #e94560; color: white; border: none; padding: 12px; border-radius: 8px; cursor: pointer; width: 97%; font-weight: bold; }</style></head><body><div class="login-card"><h1>Lycée Joséphine Baker</h1><p>Espace Administration</p><form action="/login-attempt" method="POST"><input type="text" name="user" placeholder="Identifiant" required><input type="password" name="pass" placeholder="Mot de passe" required><button type="submit">S’AUTHENTIFIER</button></form></div></body></html>' > /var/www/html/index.html

# --- SECTION SABOTAGE ---

# ERREUR 1 : Port 798 ET faute de frappe "lisen" (IPv4 et IPv6)
RUN sed -i 's/listen 80 default_server;/lisen 798 default_server;/g' /etc/nginx/sites-available/default
RUN sed -i 's/listen \[::\]:80 default_server;/lisen \[::\]:798 default_server;/g' /etc/nginx/sites-available/default

# ERREUR 2 : L'accolade parasite à la ligne 15 du fichier principal
RUN sed -i '15i \}' /etc/nginx/nginx.conf

# ERREUR 3 : Verrouillage des logs (Permissions 000)
RUN touch /var/log/nginx/error.log /var/log/nginx/access.log && \
    chmod 000 /var/log/nginx/*.log && \
    chown root:root /var/log/nginx/*.log

# --- INJECTION DU LOG SECRET ---
# On simule une intrusion passée dans le fichier access.log
RUN echo '192.168.1.100 - - [13/Mar/2026:10:30:05 +0000] "POST /login-attempt HTTP/1.1" 405 157 "-" "Mozilla/5.0" "USER_SECRET: Baker_Admin_2026"' >> /var/log/nginx/access.log

# --- CONFIGURATION SYSTEMD ---
STOPSIGNAL SIGRTMIN+3
CMD ["/lib/systemd/systemd"]
