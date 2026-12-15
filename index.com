<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>The Infinite Multiverse - Column Cascade [B2B RGS Client]</title>
    <style>
        * {
            box-sizing: border-box;
            margin: 0;
            padding: 0;
            touch-action: none;
            user-select: none;
            -webkit-tap-highlight-color: transparent;
        }
        body, html {
            width: 100%;
            height: 100%;
            overflow: hidden;
            background-color: #010103;
            font-family: 'Courier New', monospace;
            color: #00f0ff;
        }
        #parallaxCanvas3D {
            display: block;
            width: 100%;
            height: 100%;
            cursor: pointer;
        }

        /* Top Regulatory Header Bar */
        .reg-bar {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 32px;
            background: rgba(2, 3, 10, 0.95);
            border-bottom: 1px solid #222;
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 0 14px;
            font-size: 11px;
            color: #94a3b8;
            z-index: 200;
            white-space: nowrap;
            overflow: hidden;
        }
        .reg-bar span strong {
            color: #00f0ff;
        }

        /* Active Free Spins Top Banner */
        .bonus-banner {
            display: none;
            position: absolute;
            top: 40px;
            left: 50%;
            transform: translateX(-50%);
            background: linear-gradient(90deg, rgba(255,0,85,0.92), rgba(168,85,247,0.92));
            border: 2px solid #ffff00;
            border-radius: 10px;
            padding: 6px 20px;
            color: #ffff00;
            font-weight: bold;
            font-size: 13px;
            letter-spacing: 1.5px;
            box-shadow: 0 0 25px rgba(255, 255, 0, 0.55);
            z-index: 180;
            white-space: nowrap;
            text-shadow: 0 0 8px #000;
        }

        /* Top Utility & B2B Pitch Controls */
        .top-controls {
            position: absolute;
            top: 42px;
            right: 16px;
            display: flex;
            gap: 8px;
            z-index: 150;
            flex-wrap: wrap;
            justify-content: flex-end;
        }
        .ctrl-btn {
            background: rgba(5, 6, 15, 0.9);
            color: #00f0ff;
            border: 2px solid #00f0ff;
            padding: 7px 10px;
            cursor: pointer;
            font-weight: bold;
            font-family: inherit;
            font-size: 11px;
            border-radius: 4px;
            transition: all 0.15s ease;
        }
        .ctrl-btn:hover:not(:disabled) {
            background: rgba(0, 240, 255, 0.2);
        }
        .ctrl-btn:disabled {
            opacity: 0.45;
            cursor: not-allowed;
        }
        .pitch-btn {
            border-color: #39ff14;
            color: #39ff14;
            box-shadow: 0 0 12px rgba(57, 255, 20, 0.3);
        }
        .redb-btn {
            border-color: #ff2a55;
            color: #ff2a55;
            box-shadow: 0 0 12px rgba(255, 42, 85, 0.35);
        }

        /* Paytable Toggle Button ('PT' icon) */
        .pt-toggle-btn {
            position: absolute;
            top: 42px;
            left: 16px;
            width: 40px;
            height: 40px;
            background: rgba(5, 6, 15, 0.92);
            border: 2px solid #00f0ff;
            border-radius: 8px;
            color: #00f0ff;
            font-family: inherit;
            font-weight: bold;
            font-size: 13px;
            cursor: pointer;
            z-index: 170;
            box-shadow: 0 0 14px rgba(0, 240, 255, 0.35);
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .pt-toggle-btn.active {
            border-color: #ff0055;
            color: #ff0055;
        }

        /* Collapsible Multiplier Paytable */
        .paytable {
            position: absolute;
            top: 90px;
            left: 16px;
            background: rgba(5, 6, 15, 0.95);
            border: 2px solid #00f0ff;
            border-radius: 8px;
            padding: 12px 14px;
            font-size: 11px;
            letter-spacing: 1px;
            box-shadow: 0 0 20px rgba(0,240,255,0.35);
            z-index: 190;
            display: flex;
            flex-direction: column;
            gap: 7px;
            transition: opacity 0.18s ease, transform 0.18s ease;
        }
        .paytable.minimized {
            opacity: 0;
            pointer-events: none;
            transform: translateY(-8px) scale(0.95);
        }
        .paytable-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 1px dashed #ff0055;
            padding-bottom: 4px;
            gap: 12px;
        }
        .paytable-title {
            color: #ff0055;
            font-weight: bold;
        }
        .paytable-close-btn {
            background: transparent;
            border: 1px solid #ff0055;
            color: #ff0055;
            font-family: inherit;
            font-weight: bold;
            font-size: 11px;
            padding: 1px 6px;
            border-radius: 4px;
            cursor: pointer;
        }
        .paytable-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
        }
        .paytable-icons {
            display: flex;
            gap: 3px;
            align-items: center;
        }
        .paytable-row span {
            color: #39ff14;
            font-weight: bold;
        }

        /* PC: Left-Hand Stack of 3 Treasure Chests */
        .chests-column {
            position: absolute;
            bottom: 18px;
            left: 16px;
            display: flex;
            flex-direction: column;
            gap: 10px;
            z-index: 155;
        }
        .chest-card {
            background: rgba(5, 6, 15, 0.95);
            border: 2px solid #ffb703;
            border-radius: 12px;
            padding: 8px 12px;
            display: flex;
            align-items: center;
            gap: 10px;
            transition: transform 0.18s cubic-bezier(0.22, 1, 0.36, 1), box-shadow 0.2s ease, border-color 0.2s ease;
        }
        .chest-card.chest-redb {
            border-color: #ff2a55;
            box-shadow: 0 0 18px rgba(255, 42, 85, 0.35);
        }
        .chest-card.chest-purple {
            border-color: #a855f7;
            box-shadow: 0 0 18px rgba(168, 85, 247, 0.38);
        }
        .chest-card.chest-gold {
            border-color: #ffb703;
            box-shadow: 0 0 18px rgba(255, 183, 3, 0.38);
        }

        .chest-card.gobble-chomp {
            transform: scale(1.18) rotate(-2deg);
            border-color: #39ff14;
            box-shadow: 0 0 34px rgba(57, 255, 20, 0.95);
        }
        .chest-info {
            display: flex;
            flex-direction: column;
            gap: 3px;
        }
        .chest-title {
            font-size: 10px;
            font-weight: bold;
            letter-spacing: 0.8px;
        }
        .chest-redb .chest-title { color: #ff2a55; }
        .chest-purple .chest-title { color: #c084fc; }
        .chest-gold .chest-title { color: #ffb703; }

        .chest-bar-bg {
            width: 88px;
            height: 8px;
            background: #11152b;
            border: 1px solid rgba(255,255,255,0.25);
            border-radius: 4px;
            overflow: hidden;
        }
        .chest-bar-fill {
            height: 100%;
            width: 0%;
            transition: width 0.5s ease;
        }
        .chest-purple .chest-bar-fill {
            background: linear-gradient(90deg, #6b21a8, #c084fc, #39ff14);
        }
        .chest-gold .chest-bar-fill {
            background: linear-gradient(90deg, #ff0055, #ffb703, #39ff14);
        }
        .chest-sub {
            font-size: 10px;
            color: #39ff14;
            font-weight: bold;
        }
        .redb-counter-badge {
            background: rgba(255, 42, 85, 0.2);
            border: 1px solid #ff2a55;
            color: #ff2a55;
            font-weight: bold;
            font-size: 12px;
            padding: 2px 8px;
            border-radius: 6px;
            text-align: center;
        }

        /* Spin Button */
        .spin-btn-container {
            position: absolute;
            top: 50%;
            right: 25px;
            transform: translateY(-50%);
            z-index: 140;
        }
        .spin-btn {
            background: rgba(5, 6, 15, 0.92);
            border: 3px solid #ff0055;
            width: 96px;
            height: 96px;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            border-radius: 18px;
            box-shadow: 0 0 25px rgba(255,0,85,0.4);
            transition: all 0.15s ease;
            color: #fff;
            font-family: inherit;
            font-weight: bold;
            font-size: 11px;
            gap: 4px;
        }
        .spin-btn:hover:not(:disabled) {
            background: rgba(255, 0, 85, 0.25);
            border-color: #39ff14;
            box-shadow: 0 0 30px rgba(57,255,20,0.6);
        }
        .spin-btn:disabled {
            opacity: 0.45;
            cursor: not-allowed;
            border-color: #555;
            box-shadow: none;
        }

        /* Bottom Casino Console Bar */
        .casino-console {
            position: absolute;
            bottom: 16px;
            left: 50%;
            transform: translateX(-50%);
            background: rgba(5, 6, 15, 0.94);
            border: 2px solid #ff0055;
            border-radius: 10px;
            padding: 10px 20px;
            box-shadow: 0 0 25px rgba(255,0,85,0.3);
            display: flex;
            align-items: center;
            gap: 24px;
            z-index: 140;
            white-space: nowrap;
        }
        .console-box {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 3px;
        }
        .console-label {
            font-size: 10px;
            color: #94a3b8;
            letter-spacing: 1.5px;
        }
        .console-value {
            font-size: 15px;
            font-weight: bold;
            color: #39ff14;
            text-shadow: 0 0 8px rgba(57,255,20,0.6);
            transition: transform 0.2s ease, color 0.2s ease;
        }
        .console-value.balance-pop {
            transform: scale(1.22);
            color: #ffff00;
            text-shadow: 0 0 14px rgba(255, 255, 0, 0.9);
        }
        .bet-controls {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .bet-step-btn {
            background: #11152b;
            border: 1px solid #00f0ff;
            color: #00f0ff;
            width: 26px;
            height: 26px;
            border-radius: 4px;
            font-weight: bold;
            cursor: pointer;
        }
        .bet-step-btn:disabled {
            opacity: 0.4;
            cursor: not-allowed;
        }

        /* Modals */
        .modal-backdrop {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(0, 0, 0, 0.85);
            z-index: 300;
            align-items: center;
            justify-content: center;
        }
        .modal-card {
            background: #070917;
            border: 2px solid #00f0ff;
            border-radius: 10px;
            max-width: 560px;
            width: 90%;
            padding: 24px;
            color: #e2e8f0;
            line-height: 1.5;
            font-size: 13px;
        }
        .modal-card h2 {
            color: #ff0055;
            margin-bottom: 12px;
        }
        .modal-card ul {
            margin: 12px 0 18px 20px;
        }
        .modal-card li {
            margin-bottom: 8px;
        }
        .bonus-splash-card {
            background: radial-gradient(circle at center, #1b0633 0%, #05060f 100%);
            border: 3px solid #ffff00;
            border-radius: 16px;
            padding: 30px 24px;
            max-width: 440px;
            width: 88%;
            text-align: center;
            box-shadow: 0 0 50px rgba(255, 255, 0, 0.65);
        }
        .bonus-splash-card h2 {
            color: #ffff00;
            font-size: 23px;
            margin-bottom: 10px;
            text-shadow: 0 0 14px #ff0055;
        }
        .bonus-splash-card p {
            color: #00f0ff;
            font-size: 14px;
            margin-bottom: 20px;
            line-height: 1.5;
        }

        /* MOBILE BOTTOM HORIZONTAL BAR: 3 compact chests neatly spaced */
        @media (max-width: 768px) {
            .reg-bar {
                font-size: 9px;
                padding: 0 8px;
            }
            .bonus-banner {
                top: 76px;
                font-size: 10px;
                padding: 4px 10px;
            }
            .top-controls {
                top: 38px;
                right: 8px;
                gap: 4px;
            }
            .ctrl-btn {
                padding: 5px 7px;
                font-size: 9px;
            }
            .pt-toggle-btn {
                top: 38px;
                left: 8px;
                width: 36px;
                height: 36px;
                font-size: 12px;
            }
            .paytable {
                top: 80px;
                left: 8px;
                padding: 10px 12px;
                font-size: 11px;
            }

            .chests-column {
                position: absolute;
                bottom: 74px;
                left: 50%;
                transform: translateX(-50%);
                width: calc(100% - 16px);
                max-width: 440px;
                display: flex;
                flex-direction: row;
                justify-content: space-between;
                gap: 4px;
                z-index: 155;
            }
            .chest-card {
                flex: 1;
                padding: 4px 6px;
                gap: 5px;
                border-radius: 8px;
                justify-content: center;
            }
            .chest-card.chest-redb {
                position: static;
                width: auto;
            }
            .chest-title {
                font-size: 6.5px;
                letter-spacing: 0.2px;
            }
            .chest-bar-bg {
                width: 42px;
                height: 5px;
            }
            .chest-sub {
                font-size: 6.5px;
            }
            .redb-counter-badge {
                font-size: 8px;
                padding: 1px 3px;
            }
            .spin-btn-container {
                top: auto;
                bottom: 132px;
                right: 12px;
                transform: none;
            }
            .spin-btn {
                width: 64px;
                height: 64px;
                border-radius: 14px;
                font-size: 10px;
            }
            .casino-console {
                bottom: 6px;
                width: calc(100% - 16px);
                justify-content: space-around;
                padding: 6px 8px;
                gap: 6px;
            }
            .console-label {
                font-size: 8px;
            }
            .console-value {
                font-size: 12px;
            }
        }
    </style>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js"></script>
</head>
<body>

    <!-- Regulatory Compliance Header -->
    <div class="reg-bar">
        <span>RGS: <strong id="rgsStatusText">CONNECTING...</strong> | RTP: <strong>96.05%</strong> | MAX: <strong>5,000x</strong></span>
        <span>TIME: <strong id="sessionClock">00:00</strong> | ID: <strong id="roundIdDisplay">-</strong></span>
    </div>

    <!-- Active Free Spins Top Banner -->
    <div class="bonus-banner" id="bonusBanner">★ BONUS FREE SPINS: <span id="fsCounterText">10</span> LEFT ★</div>

    <!-- 'PT' Paytable Toggle Icon -->
    <button class="pt-toggle-btn" id="ptToggleBtn" aria-label="Toggle Paytable">PT</button>

    <!-- Top Utility & B2B Pitch Controls -->
    <div class="top-controls">
        <button class="ctrl-btn redb-btn" id="forceRedBBtn">🅱️ 3x RED B</button>
        <button class="ctrl-btn pitch-btn" id="forceCascadeBtn">⚡ 3D £10+</button>
        <button class="ctrl-btn" id="rulesBtn">? RULES</button>
        <button class="ctrl-btn" id="audioBtn">🔊 ON</button>
    </div>

    <!-- Collapsible Multiplier Paytable -->
    <div class="paytable minimized" id="paytablePanel">
        <div class="paytable-header">
            <div class="paytable-title">PAYTABLE (x BET)</div>
            <button class="paytable-close-btn" id="ptCloseBtn">X</button>
        </div>
        <div class="paytable-row">
            <div class="paytable-icons"><canvas width="18" height="18" id="p-cherry"></canvas><canvas width="18" height="18" id="p-cherry2"></canvas><canvas width="18" height="18" id="p-cherry3"></canvas></div>
            <span>0.015x</span>
        </div>
        <div class="paytable-row">
            <div class="paytable-icons"><canvas width="18" height="18" id="p-diamond"></canvas><canvas width="18" height="18" id="p-diamond2"></canvas><canvas width="18" height="18" id="p-diamond3"></canvas></div>
            <span>0.025x</span>
        </div>
        <div class="paytable-row">
            <div class="paytable-icons"><canvas width="18" height="18" id="p-box"></canvas><canvas width="18" height="18" id="p-box2"></canvas><canvas width="18" height="18" id="p-box3"></canvas></div>
            <span>0.04x</span>
        </div>
        <div class="paytable-row">
            <div class="paytable-icons"><canvas width="18" height="18" id="p-star"></canvas><canvas width="18" height="18" id="p-star2"></canvas><canvas width="18" height="18" id="p-star3"></canvas></div>
            <span>0.06x</span>
        </div>
        <div class="paytable-row">
            <div class="paytable-icons"><canvas width="18" height="18" id="p-bar"></canvas><canvas width="18" height="18" id="p-bar2"></canvas><canvas width="18" height="18" id="p-bar3"></canvas></div>
            <span>0.10x</span>
        </div>
        <div class="paytable-row">
            <div class="paytable-icons"><canvas width="18" height="18" id="p-wild"></canvas><canvas width="18" height="18" id="p-wild2"></canvas><canvas width="18" height="18" id="p-wild3"></canvas></div>
            <span>2x–5x WILD</span>
        </div>
    </div>

    <!-- 3 TREASURE CHESTS: Horizontal Bar on Mobile, Stacked on PC -->
    <div class="chests-column">
        <!-- 1. TOP CHEST: Red 'B' Vault -->
        <div class="chest-card chest-redb" id="topRedBChestHud">
            <canvas width="36" height="32" id="chestCanvasTop"></canvas>
            <div class="chest-info">
                <div class="chest-title">RED 'B' VAULT</div>
                <div class="redb-counter-badge" id="redBCountText">0 WILDS</div>
                <div class="chest-sub" id="redBStatusText">COLLECTING 'B'</div>
            </div>
        </div>

        <!-- 2. MIDDLE CHEST: Grand Purple Chest (£0.10+) -->
        <div class="chest-card chest-purple" id="midPurpleChestHud">
            <canvas width="36" height="32" id="chestCanvasMid"></canvas>
            <div class="chest-info">
                <div class="chest-title">GRAND CHEST (£0.10+)</div>
                <div class="chest-bar-bg">
                    <div class="chest-bar-fill" id="purpleChestBarFill"></div>
                </div>
                <div class="chest-sub" id="purpleChestStatusText">CASCADING ROWS</div>
            </div>
        </div>

        <!-- 3. BOTTOM CHEST: Gold Mystery Chest (< £0.10) -->
        <div class="chest-card chest-gold" id="botGoldChestHud">
            <canvas width="36" height="32" id="chestCanvasBot"></canvas>
            <div class="chest-info">
                <div class="chest-title">MYSTERY CHEST (&lt;£0.10)</div>
                <div class="chest-bar-bg">
                    <div class="chest-bar-fill" id="goldChestBarFill"></div>
                </div>
                <div class="chest-sub" id="goldChestStatusText">STICKY WILDS</div>
            </div>
        </div>
    </div>

    <!-- Spin Trigger -->
    <div class="spin-btn-container">
        <button class="spin-btn" id="spinBtn">
            <canvas width="40" height="40" id="spinBtnIcon"></canvas>
            <span id="spinBtnLabel">SPIN</span>
        </button>
    </div>

    <!-- Bottom Casino Console -->
    <div class="casino-console">
        <div class="console-box">
            <div class="console-label">BALANCE</div>
            <div class="console-value" id="creditVal">£1,000.00</div>
        </div>
        <div class="console-box">
            <div class="console-label">TOTAL BET</div>
            <div class="bet-controls">
                <button class="bet-step-btn" id="betDownBtn">-</button>
                <div class="console-value" id="betVal">£1.00</div>
                <button class="bet-step-btn" id="betUpBtn">+</button>
            </div>
        </div>
        <div class="console-box">
            <div class="console-label">WIN / TALLY</div>
            <div class="console-value" id="winVal">£0.00</div>
        </div>
    </div>

    <!-- Rules Modal -->
    <div class="modal-backdrop" id="rulesModal">
        <div class="modal-card">
            <h2>THE INFINITE MULTIVERSE - 3-CHEST RULES</h2>
            <ul>
                <li><strong>Bottom Gold Chest (Micro wins):</strong> Gobbles up all small wins. Pops at random into <strong>10 Sticky Wild Free Spins</strong>.</li>
                <li><strong>Middle Purple Grand Chest (Big wins):</strong> Collects larger wins. Pops into <strong>10 Cascading Full-Row Wild Free Spins</strong> where wilds flood entire rows!</li>
                <li><strong>Top Crimson 'B' Vault:</strong> Missed Red 'B' symbols fly up into the Top Vault. Landing <strong>3 Red 'B's in any row</strong> empties the vault onto the landed reels as extra Multiplier Wilds!</li>
                <li><strong>Theoretical RTP & Malfunction:</strong> Theoretical RTP is 96.05%. Max win capped at 5,000x Total Bet. Malfunction voids all pays and plays.</li>
            </ul>
            <button class="ctrl-btn" id="closeRulesBtn">CLOSE RULES</button>
        </div>
    </div>

    <!-- Bonus Trigger Splash Modal -->
    <div class="modal-backdrop" id="bonusSplashModal">
        <div class="bonus-splash-card">
            <h2 id="bonusSplashTitle">CHEST POPPED!</h2>
            <p id="bonusSplashDesc"><strong>10 FREE SPINS AWARDED!</strong></p>
            <button class="ctrl-btn pitch-btn" id="startBonusBtn">START FREE SPINS</button>
        </div>
    </div>

    <canvas id="parallaxCanvas3D"></canvas>

    <script>
        // --- REALISTIC TREASURE CHEST VECTOR RENDERER WITH GROWING COIN PILES & OPENING GLOW ---
        function drawChestCanvas(canvasId, baseColor, rawFillRatio = 0, openProgress = 0) {
            const cvs = document.getElementById(canvasId);
            if (!cvs) return;
            const c = cvs.getContext('2d');
            c.clearRect(0, 0, cvs.width, cvs.height);
            c.save();

            // Normalize fillRatio to handle both 0-1 and 0-100 ranges safely
            const fillRatio = rawFillRatio > 1 ? rawFillRatio / 100 : rawFillRatio;

            if (openProgress > 0) {
                c.save();
                const glowIntensity = Math.min(1.0, openProgress);
                c.shadowColor = baseColor;
                c.shadowBlur = 12 + glowIntensity * 22;
                c.fillStyle = baseColor;
                c.globalAlpha = 0.35 + glowIntensity * 0.65;

                c.beginPath();
                c.moveTo(18, 14);
                c.lineTo(3, 2 - glowIntensity * 7);
                c.lineTo(33, 2 - glowIntensity * 7);
                c.closePath();
                c.fill();
                c.restore();
            }

            // --- GENEROUS COIN PILE RENDERING ---
            if (fillRatio > 0.005 || openProgress > 0) {
                c.save();
                c.shadowColor = "#ffb703";
                c.shadowBlur = 8;
                
                // Scale coin count up dynamically based on fill ratio
                const effectiveRatio = Math.max(0.12, fillRatio);
                const coinCount = Math.max(4, Math.floor(effectiveRatio * 26));
                
                for (let i = 0; i < coinCount; i++) {
                    const cx = 5 + (i * 2.6) % 26;
                    const cy = 25 - (i * 0.5) - (fillRatio * 9);
                    c.fillStyle = i % 2 === 0 ? "#ffb703" : "#ffe600";
                    c.beginPath();
                    c.arc(cx, cy, 3.5, 0, Math.PI * 2);
                    c.fill();
                }
                c.restore();
            }

            // Chest Box Base
            c.fillStyle = "#3d2314";
            c.strokeStyle = baseColor;
            c.lineWidth = 1.8;
            c.fillRect(3, 15, 30, 15);
            c.strokeRect(3, 15, 30, 15);

            c.fillStyle = "#1a1a24";
            c.fillRect(7, 15, 3, 15);
            c.fillRect(26, 15, 3, 15);

            // Chest Lid
            const lidLift = openProgress * 11;
            c.save();
            c.translate(18, 15);
            c.rotate(-openProgress * 0.55);
            c.fillStyle = "#4a2c17";
            c.strokeStyle = baseColor;
            c.lineWidth = 1.8;
            c.beginPath();
            c.moveTo(-15, 0);
            c.quadraticCurveTo(0, -11, 15, 0);
            c.closePath();
            c.fill();
            c.stroke();
            c.restore();

            // Lock / Clasp
            c.fillStyle = openProgress > 0 ? "#39ff14" : "#00f0ff";
            c.shadowColor = openProgress > 0 ? "#39ff14" : "#00f0ff";
            c.shadowBlur = 6;
            c.fillRect(15, 12 - lidLift * 0.3, 6, 6);

            c.restore();
        }

        let chestOpenAnim = { top: 0, mid: 0, bot: 0 };

        function refreshAllChestIcons() {
            drawChestCanvas('chestCanvasTop', '#ff2a55', Math.min(1, topChestBCount / 5), chestOpenAnim.top);
            drawChestCanvas('chestCanvasMid', '#c084fc', purpleChestFillPct, chestOpenAnim.mid);
            drawChestCanvas('chestCanvasBot', '#ffb703', smallChestFillPct, chestOpenAnim.bot);
        }

        function triggerChestLidOpen(chestKey, durationMs = 1200) {
            const startTime = Date.now();
            function stepAnim() {
                const elapsed = Date.now() - startTime;
                const progress = Math.min(1.0, elapsed / durationMs);
                chestOpenAnim[chestKey] = Math.sin(progress * Math.PI);
                refreshAllChestIcons();
                if (progress < 1.0) {
                    requestAnimationFrame(stepAnim);
                } else {
                    chestOpenAnim[chestKey] = 0;
                    refreshAllChestIcons();
                }
            }
            stepAnim();
        }

        // --- PAYTABLE TOGGLE ---
        const paytablePanel = document.getElementById('paytablePanel');
        const ptToggleBtn = document.getElementById('ptToggleBtn');
        const ptCloseBtn = document.getElementById('ptCloseBtn');

        function togglePaytable(e) {
            if (e) e.stopPropagation();
            const isMinimized = paytablePanel.classList.toggle('minimized');
            ptToggleBtn.classList.toggle('active', !isMinimized);
        }

        ptToggleBtn.addEventListener('click', togglePaytable);
        ptCloseBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            paytablePanel.classList.add('minimized');
            ptToggleBtn.classList.remove('active');
        });

        // --- STATE ---
        let currencySymbol = "£";
        let balanceCents = 100000;
        const betLevelsCents = [20, 50, 100, 200, 500, 1000];
        let currentBetIdx = 2;
        let isRgsConnected = false;

        let smallChestFillPct = 0;
        let purpleChestFillPct = 0;
        let topChestBCount = 0;
        let activeBonusMode = null;
        let freeSpinsRemaining = 0;
        let stickyWildsState = [{}, {}, {}];

        function formatMoney(cents) {
            return currencySymbol + (cents / 100).toFixed(2);
        }

        function updateAllChestUI() {
            document.getElementById('goldChestBarFill').style.width = `${Math.min(100, smallChestFillPct)}%`;
            document.getElementById('purpleChestBarFill').style.width = `${Math.min(100, purpleChestFillPct)}%`;
            document.getElementById('redBCountText').innerText = `${topChestBCount} WILD${topChestBCount === 1 ? '' : 'S'}`;

            document.getElementById('goldChestStatusText').innerText = activeBonusMode === 'STICKY_WILDS'
                ? "BONUS ACTIVE!"
                : (smallChestFillPct >= 95 ? "READY TO POP?" : "STICKY WILDS");

            document.getElementById('purpleChestStatusText').innerText = activeBonusMode === 'CASCADING_WILDS'
                ? "CASCADE ACTIVE!"
                : (purpleChestFillPct >= 95 ? "BRIMMING!" : "CASCADING ROWS");

            document.getElementById('redBStatusText').innerText = topChestBCount > 0
                ? "3 IN ROW UNLEASHES"
                : "COLLECTING 'B'";

            refreshAllChestIcons();

            const bonusBanner = document.getElementById('bonusBanner');
            const spinBtnLabel = document.getElementById('spinBtnLabel');
            if (freeSpinsRemaining > 0) {
                bonusBanner.style.display = 'block';
                const modeTitle = activeBonusMode === 'CASCADING_WILDS' ? "CASCADING ROW WILDS" : "STICKY WILD FREE SPINS";
                bonusBanner.innerHTML = `★ ${modeTitle}: <span id="fsCounterText">${freeSpinsRemaining}</span> LEFT ★`;
                spinBtnLabel.innerText = `FREE (${freeSpinsRemaining})`;
            } else {
                bonusBanner.style.display = 'none';
                spinBtnLabel.innerText = 'SPIN';
            }
        }

        const sessionStart = Date.now();
        setInterval(() => {
            const elapsedSec = Math.floor((Date.now() - sessionStart) / 1000);
            const mins = String(Math.floor(elapsedSec / 60)).padStart(2, '0');
            const secs = String(elapsedSec % 60).padStart(2, '0');
            document.getElementById('sessionClock').innerText = `${mins}:${secs}`;
        }, 1000);

        // --- RGS NETWORK LAYER ---
        const RGS_BASE_URL = "";

        async function initRgsSession() {
            try {
                const res = await fetch(`${RGS_BASE_URL}/api/init`);
                if (!res.ok) throw new Error("Offline");
                const data = await res.json();
                balanceCents = data.balanceCents;
                currencySymbol = data.currency;
                smallChestFillPct = data.smallChestFillPct ?? 0;
                purpleChestFillPct = data.purpleChestFillPct ?? 0;
                topChestBCount = data.topChestBCount ?? 0;
                activeBonusMode = data.bonusMode || null;
                freeSpinsRemaining = data.freeSpinsRemaining || 0;
                stickyWildsState = data.stickyWilds || [{}, {}, {}];
                isRgsConnected = true;
                document.getElementById('rgsStatusText').innerText = "LIVE RGS SERVER";
                document.getElementById('rgsStatusText').style.color = "#39ff14";
            } catch (e) {
                isRgsConnected = false;
                document.getElementById('rgsStatusText').innerText = "LOCAL SANDBOX";
                document.getElementById('rgsStatusText').style.color = "#ffb703";
            }
            updateHudMoney();
            updateAllChestUI();
        }

        function localFallbackRgsSpin(betCents, forceMode) {
            const isFreeSpin = freeSpinsRemaining > 0;
            const currentMode = isFreeSpin ? activeBonusMode : null;
            if (!isFreeSpin) {
                balanceCents -= betCents;
            } else {
                freeSpinsRemaining--;
            }

            const payouts = { 0: 0.015, 1: 0.025, 2: 0.040, 3: 0.060, 4: 0.100 };
            const pickSym = () => {
                const r = Math.random();
                if (!isFreeSpin && r < 0.08) return 6;
                if (r < 0.14) return 5;
                return Math.floor(Math.random() * 5);
            };

            const layers = [0, 1, 2].map(l => {
                const grid = [
                    [pickSym(), pickSym(), pickSym()],
                    [pickSym(), -1,        pickSym()],
                    [pickSym(), pickSym(), pickSym()]
                ];
                const wildMultipliers = {};
                if (currentMode === 'STICKY_WILDS') {
                    for (const [k, mult] of Object.entries(stickyWildsState[l])) {
                        const [r, c] = k.split('_').map(Number);
                        grid[r][c] = 5;
                        wildMultipliers[k] = mult;
                    }
                }
                if (currentMode === 'CASCADING_WILDS') {
                    const cRow = Math.random() < 0.5 ? 0 : 2;
                    const cMult = Math.floor(Math.random() * 4) + 2;
                    for (let c = 0; c < 3; c++) {
                        grid[cRow][c] = 5;
                        wildMultipliers[`${cRow}_${c}`] = cMult;
                    }
                }
                return { layerIndex: l, grid, wildMultipliers, paylines: [], layerWinCents: 0 };
            });

            if (forceMode === '3D_CASCADE') {
                layers[0].grid[0][0] = 4;
                layers[1].grid[0][0] = 5;
                layers[2].grid[0][0] = 4;
                layers[1].wildMultipliers["0_0"] = 4;
            } else if (forceMode === 'RED_B_TRIGGER') {
                layers[0].grid[0][0] = 6;
                layers[0].grid[0][1] = 6;
                layers[0].grid[0][2] = 6;
                topChestBCount = Math.max(topChestBCount, 3);
            }

            if (currentMode === 'STICKY_WILDS') {
                for (let l = 0; l < 3; l++) {
                    for (let r = 0; r < 3; r++) {
                        for (let c = 0; c < 3; c++) {
                            if (r === 1 && c === 1) continue;
                            if (layers[l].grid[r][c] === 5) {
                                const k = `${r}_${c}`;
                                if (!stickyWildsState[l][k]) {
                                    const m = layers[l].wildMultipliers[k] || (Math.floor(Math.random() * 4) + 2);
                                    stickyWildsState[l][k] = m;
                                    layers[l].wildMultipliers[k] = m;
                                }
                            }
                        }
                    }
                }
            }

            let triggeredRedBRow = null;
            const missedRedBs = [];
            if (!isFreeSpin) {
                for (let l = 0; l < 3; l++) {
                    for (const r of [0, 2]) {
                        if (layers[l].grid[r][0] === 6 && layers[l].grid[r][1] === 6 && layers[l].grid[r][2] === 6) {
                            if (!triggeredRedBRow) triggeredRedBRow = { layerIdx: l, row: r };
                        }
                    }
                }
                if (!triggeredRedBRow) {
                    for (let l = 0; l < 3; l++) {
                        for (let r = 0; r < 3; r++) {
                            for (let c = 0; c < 3; c++) {
                                if (r === 1 && c === 1) continue;
                                if (layers[l].grid[r][c] === 6) missedRedBs.push({ layerIdx: l, r, c });
                            }
                        }
                    }
                    topChestBCount += missedRedBs.length;
                }
            }

            const redBDeployedWilds = [];
            if (triggeredRedBRow) {
                const count = Math.max(1, topChestBCount);
                topChestBCount = 0;
                const candidates = [];
                for (let l = 0; l < 3; l++) {
                    for (let r = 0; r < 3; r++) {
                        for (let c = 0; c < 3; c++) {
                            if (r === 1 && c === 1) continue;
                            if (layers[l].grid[r][c] !== 5) candidates.push({ layerIdx: l, r, c });
                        }
                    }
                }
                candidates.sort(() => Math.random() - 0.5);
                for (let i = 0; i < Math.min(count, candidates.length); i++) {
                    const t = candidates[i];
                    const mult = Math.floor(Math.random() * 4) + 2;
                    layers[t.layerIdx].grid[t.r][t.c] = 5;
                    layers[t.layerIdx].wildMultipliers[`${t.r}_${t.c}`] = mult;
                    redBDeployedWilds.push({ layerIdx: t.layerIdx, r: t.r, c: t.c, multiplier: mult });
                }
            }

            const evalThree = (s1, s2, s3) => {
                if (s1 === 6 || s2 === 6 || s3 === 6) return { match: false, symbol: -1 };
                const nw = [s1, s2, s3].filter(s => s !== 5);
                if (nw.length === 0) return { match: true, symbol: 4 };
                if (nw.every(s => s === nw[0])) return { match: true, symbol: nw[0] };
                return { match: false, symbol: -1 };
            };

            const lines2D = [
                { name: 'top', coords: [[0,0],[0,1],[0,2]] },
                { name: 'bottom', coords: [[2,0],[2,1],[2,2]] },
                { name: 'left', coords: [[0,0],[1,0],[2,0]] },
                { name: 'right', coords: [[0,2],[1,2],[2,2]] }
            ];

            let totalRoundWinCents = 0;
            let smallEvents = 0, bigEvents = 0;

            layers.forEach(layer => {
                lines2D.forEach(pl => {
                    const [[r1,c1],[r2,c2],[r3,c3]] = pl.coords;
                    const s1 = layer.grid[r1][c1], s2 = layer.grid[r2][c2], s3 = layer.grid[r3][c3];
                    const ev = evalThree(s1, s2, s3);
                    if (ev.match) {
                        let mult = 1;
                        [[r1,c1,s1],[r2,c2,s2],[r3,c3,s3]].forEach(([r,c,s]) => {
                            if (s === 5) {
                                const k = `${r}_${c}`;
                                if (!layer.wildMultipliers[k]) layer.wildMultipliers[k] = Math.floor(Math.random() * 4) + 2;
                                mult *= layer.wildMultipliers[k];
                            }
                        });
                        const w = Math.max(1, Math.round(betCents * payouts[ev.symbol] * mult));
                        layer.paylines.push({ line: pl.name, symbol: ev.symbol, multiplier: mult, winCents: w });
                        layer.layerWinCents += w;
                        if (w < 8) smallEvents++; else bigEvents++;
                    }
                });
                totalRoundWinCents += layer.layerWinCents;
            });

            const crossLayerMatches = [];
            [{r:0,c:0},{r:0,c:1},{r:0,c:2},{r:1,c:0},{r:1,c:2},{r:2,c:0},{r:2,c:1},{r:2,c:2}].forEach(({r,c}) => {
                const ev = evalThree(layers[0].grid[r][c], layers[1].grid[r][c], layers[2].grid[r][c]);
                if (ev.match) {
                    let dMult = 1;
                    [0,1,2].forEach(lIdx => {
                        if (layers[lIdx].grid[r][c] === 5) {
                            const k = `${r}_${c}`;
                            if (!layers[lIdx].wildMultipliers[k]) layers[lIdx].wildMultipliers[k] = Math.floor(Math.random() * 4) + 2;
                            dMult *= layers[lIdx].wildMultipliers[k];
                        }
                    });
                    const cw = Math.max(1, Math.round(betCents * payouts[ev.symbol] * dMult));
                    crossLayerMatches.push({ r, c, symbol: ev.symbol, multiplier: dMult, winCents: cw });
                    totalRoundWinCents += cw;
                    if (cw < 20) smallEvents++; else bigEvents++;
                }
            });

            balanceCents += totalRoundWinCents;
            let triggeredBonusType = null;

            if (!isFreeSpin) {
                if (smallEvents > 0) {
                    smallChestFillPct = Math.min(100, smallChestFillPct + smallEvents * 20);
                    if (Math.random() < (smallChestFillPct >= 100 ? 0.30 : 0.12)) {
                        triggeredBonusType = 'STICKY_WILDS';
                        smallChestFillPct = 100;
                        activeBonusMode = 'STICKY_WILDS';
                        freeSpinsRemaining = 10;
                        stickyWildsState = [{}, {}, {}];
                    }
                }
                if (!triggeredBonusType && bigEvents > 0) {
                    purpleChestFillPct = Math.min(100, purpleChestFillPct + bigEvents * 14);
                    if (forceMode === '3D_CASCADE' || Math.random() < (purpleChestFillPct >= 100 ? 0.22 : 0.06)) {
                        triggeredBonusType = 'CASCADING_WILDS';
                        purpleChestFillPct = 100;
                        activeBonusMode = 'CASCADING_WILDS';
                        freeSpinsRemaining = 10;
                        stickyWildsState = [{}, {}, {}];
                    }
                }
            }

            const bonusEnded = isFreeSpin && freeSpinsRemaining === 0;
            if (bonusEnded) {
                if (activeBonusMode === 'STICKY_WILDS') smallChestFillPct = 0;
                if (activeBonusMode === 'CASCADING_WILDS') purpleChestFillPct = 0;
                activeBonusMode = null;
                stickyWildsState = [{}, {}, {}];
            }

            return {
                roundId: `SIM-${Date.now()}`,
                betCents,
                isFreeSpin,
                activeBonusMode,
                freeSpinsRemaining,
                triggeredBonusType,
                bonusEnded,
                smallChestFillPct,
                purpleChestFillPct,
                topChestBCount,
                missedRedBs,
                triggeredRedBRow,
                redBDeployedWilds,
                stickyWilds: stickyWildsState,
                totalWinCents: totalRoundWinCents,
                balanceCents,
                layers,
                crossLayerMatches
            };
        }

        async function fetchSpinOutcome(betCents, forceMode = null) {
            if (isRgsConnected) {
                const res = await fetch(`${RGS_BASE_URL}/api/spin`, {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify({ sessionId: "demo-session-001", betCents, forceMode })
                });
                return await res.json();
            }
            return localFallbackRgsSpin(betCents, forceMode);
        }

        // --- UI ICONS ---
        function drawMiniSymbol(canvasId, type) {
            let cvs = document.getElementById(canvasId);
            if(!cvs) return;
            let c = cvs.getContext('2d');
            let w = cvs.width, h = cvs.height;
            c.clearRect(0, 0, w, h);
            c.save();
            c.translate(w/2, h/2);
            c.lineWidth = w > 30 ? 3.5 : 2.2;
            let sz = w > 30 ? 15 : 7;

            if (type === 0) {
                c.strokeStyle = "#ff0055";
                c.beginPath(); c.arc(-sz*0.4, sz*0.2, sz*0.4, 0, Math.PI*2); c.stroke();
                c.beginPath(); c.arc(sz*0.4, sz*0.2, sz*0.4, 0, Math.PI*2); c.stroke();
            } else if (type === 1) {
                c.strokeStyle = "#00f0ff";
                c.beginPath(); c.moveTo(0, -sz*0.8); c.lineTo(sz*0.8, 0); c.lineTo(0, sz*0.8); c.lineTo(-sz*0.8, 0); c.closePath(); c.stroke();
            } else if (type === 2) {
                c.strokeStyle = "#ffb703";
                c.strokeRect(-sz*0.6, -sz*0.6, sz*1.2, sz*1.2);
            } else if (type === 3) {
                c.strokeStyle = "#a855f7";
                c.beginPath(); c.moveTo(0, -sz*0.8); c.lineTo(sz*0.6, 0.6*sz); c.lineTo(-sz*0.6, 0.6*sz); c.closePath(); c.stroke();
            } else if (type === 4) {
                c.strokeStyle = "#39ff14";
                c.beginPath(); c.arc(0, 0, sz*0.6, 0, Math.PI*2); c.stroke();
            } else if (type === 5) {
                c.strokeStyle = "#ffff00";
                c.font = "bold " + (w > 30 ? "15px" : "9px") + " monospace";
                c.fillStyle = "#ffff00"; c.textAlign = "center"; c.textBaseline = "middle";
                c.fillText("W", 0, 0);
                c.strokeRect(-sz*0.8, -sz*0.8, sz*1.6, sz*1.6);
            }
            c.restore();
        }

        ['p-cherry','p-cherry2','p-cherry3'].forEach(id => drawMiniSymbol(id, 0));
        ['p-diamond','p-diamond2','p-diamond3'].forEach(id => drawMiniSymbol(id, 1));
        ['p-box','p-box2','p-box3'].forEach(id => drawMiniSymbol(id, 2));
        ['p-star','p-star2','p-star3'].forEach(id => drawMiniSymbol(id, 3));
        ['p-bar','p-bar2','p-bar3'].forEach(id => drawMiniSymbol(id, 4));
        ['p-wild','p-wild2','p-wild3'].forEach(id => drawMiniSymbol(id, 5));
        drawMiniSymbol('spinBtnIcon', 3);

        const creditEl = document.getElementById('creditVal');
        const betEl = document.getElementById('betVal');
        const winEl = document.getElementById('winVal');
        const spinBtn = document.getElementById('spinBtn');
        const forceCascadeBtn = document.getElementById('forceCascadeBtn');
        const forceRedBBtn = document.getElementById('forceRedBBtn');
        const betDownBtn = document.getElementById('betDownBtn');
        const betUpBtn = document.getElementById('betUpBtn');

        function updateHudMoney() {
            creditEl.innerText = formatMoney(balanceCents);
            betEl.innerText = formatMoney(betLevelsCents[currentBetIdx]);
        }

        betDownBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            if (currentBetIdx > 0 && freeSpinsRemaining === 0) { currentBetIdx--; updateHudMoney(); }
        });
        betUpBtn.addEventListener('click', (e) => {
            e.stopPropagation();
            if (currentBetIdx < betLevelsCents.length - 1 && freeSpinsRemaining === 0) { currentBetIdx++; updateHudMoney(); }
        });

        document.getElementById('rulesBtn').addEventListener('click', (e) => {
            e.stopPropagation();
            document.getElementById('rulesModal').style.display = 'flex';
        });
        document.getElementById('closeRulesBtn').addEventListener('click', (e) => {
            e.stopPropagation();
            document.getElementById('rulesModal').style.display = 'none';
        });
        document.getElementById('startBonusBtn').addEventListener('click', (e) => {
            e.stopPropagation();
            document.getElementById('bonusSplashModal').style.display = 'none';
        });

        // --- THREE.JS 3D ENGINE ---
        const canvas = document.getElementById('parallaxCanvas3D');
        const renderer = new THREE.WebGLRenderer({ canvas: canvas, antialias: true, alpha: true });
        renderer.setSize(window.innerWidth, window.innerHeight);

        const isMobile = /Android|webOS|iPhone|iPad|iPod|BlackBerry|IEMobile|Opera Mini/i.test(navigator.userAgent);
        renderer.setPixelRatio(isMobile ? Math.min(window.devicePixelRatio, 1.5) : Math.min(window.devicePixelRatio, 2));

        const scene = new THREE.Scene();
        scene.fog = new THREE.FogExp2('#010103', 0.008);

        const mobileFov = window.innerWidth < 768 ? 78 : 65;
        const camera = new THREE.PerspectiveCamera(mobileFov, window.innerWidth / window.innerHeight, 0.05, 1000);
        const startingZ = window.innerWidth < 768 ? 60 : 42;
        camera.position.set(0, 0, startingZ);

        let targetRotationX = 0, targetRotationY = 0;
        let pointerDownPos = null;
        let hasDraggedCanvas = false;
        let lastTouchTime = 0;

        canvas.addEventListener('mousemove', (e) => {
            if (Date.now() - lastTouchTime < 500) return;
            const mx = (e.clientX / window.innerWidth) * 2 - 1;
            const my = -(e.clientY / window.innerHeight) * 2 + 1;
            targetRotationY = -mx * 0.65;
            targetRotationX = my * 0.4;
        });

        canvas.addEventListener('click', () => {
            if (Date.now() - lastTouchTime < 500) return;
            triggerSpin(null);
        });

        canvas.addEventListener('touchstart', (e) => {
            lastTouchTime = Date.now();
            if (e.touches.length === 1) {
                pointerDownPos = { x: e.touches[0].clientX, y: e.touches[0].clientY };
                hasDraggedCanvas = false;
            }
        }, { passive: true });

        canvas.addEventListener('touchmove', (e) => {
            lastTouchTime = Date.now();
            if (!pointerDownPos || e.touches.length === 0) return;
            const dx = e.touches[0].clientX - pointerDownPos.x;
            const dy = e.touches[0].clientY - pointerDownPos.y;
            if (Math.hypot(dx, dy) > 12) {
                hasDraggedCanvas = true;
                const mx = (e.touches[0].clientX / window.innerWidth) * 2 - 1;
                const my = -(e.touches[0].clientY / window.innerHeight) * 2 + 1;
                targetRotationY = -mx * 0.65;
                targetRotationX = my * 0.4;
            }
        }, { passive: true });

        canvas.addEventListener('touchend', () => {
            lastTouchTime = Date.now();
            if (pointerDownPos && !hasDraggedCanvas) {
                triggerSpin(null);
            }
            pointerDownPos = null;
            hasDraggedCanvas = false;
            targetRotationX = 0;
            targetRotationY = 0;
        });

        scene.add(new THREE.AmbientLight('#180a2b', 0.7));
        const cabinetGlow = new THREE.PointLight('#ff0055', 2.0, 150);
        cabinetGlow.position.set(0, 20, 30);
        scene.add(cabinetGlow);

        const gridHelper = new THREE.GridHelper(500, 40, '#ff0055', '#140022');
        gridHelper.position.y = -45;
        scene.add(gridHelper);

        const TOTAL_LAYERS = 3;
        const TOTAL_SYMBOLS = 7;
        let layerStates = [];
        let meshes = [];
        let textures = [];
        let depthLineGroup = new THREE.Group();
        scene.add(depthLineGroup);
        let active3DLines = [];
        let flyingSprites = [];
        let activeRoundPayload = null;
        let preSpinBalanceCents = 100000;

        for (let i = 0; i < TOTAL_LAYERS; i++) {
            layerStates.push({
                reelsStopped: [true, true, true],
                reelTimers: [0, 0, 0],
                targetSymbols: [[0,0,0],[0,5,0],[0,0,0]],
                symbols: [[0,1,2],[3,5,4],[0,1,2]],
                hasWin: false,
                activePaylines: [],
                stage: 'IDLE',
                multipliers: {},
                stickyCells: {},
                wildsToResolve: [],
                wildStates: {},
                rollingDisplayMult: 2,
                serverLayerData: null
            });
        }

        const canvasWidth = 512, canvasHeight = 512;

        function drawVectorSymbol(c, type, x, y, size, activeMultiplier = null, stage = 'IDLE', rollingVal = 2, isRolling = false, isSticky = false) {
            c.save();
            c.translate(x, y);

            if (isRolling && !isSticky) {
                c.translate(0, Math.sin(Date.now() * 0.012) * 14);
                c.filter = 'blur(1.5px)';
            }

            c.lineWidth = 5;
            c.shadowBlur = 10;

            if (type === 0) {
                c.strokeStyle = "#ff0055"; c.shadowColor = "#ff0055";
                c.beginPath(); c.arc(-size*0.2, size*0.1, size*0.2, 0, Math.PI*2); c.stroke();
                c.beginPath(); c.arc(size*0.2, size*0.1, size*0.2, 0, Math.PI*2); c.stroke();
            } else if (type === 1) {
                c.strokeStyle = "#00f0ff"; c.shadowColor = "#00f0ff";
                c.beginPath(); c.moveTo(0, -size*0.35); c.lineTo(size*0.35, 0); c.lineTo(0, size*0.35); c.lineTo(-size*0.35, 0); c.closePath(); c.stroke();
            } else if (type === 2) {
                c.strokeStyle = "#ffb703"; c.shadowColor = "#ffb703";
                c.strokeRect(-size*0.25, -size*0.25, size*0.5, size*0.5);
            } else if (type === 3) {
                c.strokeStyle = "#a855f7"; c.shadowColor = "#a855f7";
                c.beginPath(); c.moveTo(0, -size*0.35); c.lineTo(size*0.25, size*0.25); c.lineTo(-size*0.25, size*0.25); c.closePath(); c.stroke();
            } else if (type === 4) {
                c.strokeStyle = "#39ff14"; c.shadowColor = "#39ff14";
                c.beginPath(); c.arc(0, 0, size*0.3, 0, Math.PI*2); c.stroke();
            } else if (type === 5) {
                let strokeColor = isSticky ? "#ffb703" : "#ffff00";
                if (stage === 'AWAKENING') {
                    const colors = ["#ff00ff", "#00ffff", "#ff3300", "#39ff14", "#ffff00"];
                    strokeColor = colors[Math.floor(Date.now() * 0.005) % colors.length];
                    c.shadowBlur = 30;
                } else if ((stage === 'SETTLING' || stage === 'DONE' || isSticky) && activeMultiplier && activeMultiplier > 1) {
                    strokeColor = isSticky ? "#ffb703" : "#39ff14";
                    c.shadowBlur = 22;
                }

                c.strokeStyle = strokeColor;
                c.shadowColor = strokeColor;
                c.lineWidth = isSticky ? 9 : 6;
                c.strokeRect(-size*0.32, -size*0.32, size*0.64, size*0.64);

                c.font = "bold 32px monospace";
                c.fillStyle = strokeColor;
                c.textAlign = "center";
                c.textBaseline = "middle";

                let displayVal = "W";
                if ((stage === 'SETTLING' || stage === 'DONE' || isSticky) && activeMultiplier && activeMultiplier > 1) {
                    displayVal = `x${activeMultiplier}`;
                }
                c.fillText(displayVal, 0, 0);

                if (isSticky) {
                    c.font = "bold 12px monospace";
                    c.fillStyle = "#ff0055";
                    c.fillText("STICKY", 0, size * 0.45);
                }
            } else if (type === 6) {
                c.strokeStyle = "#ff2a55";
                c.shadowColor = "#ff2a55";
                c.shadowBlur = 20;
                c.lineWidth = 7;
                c.beginPath();
                c.arc(0, 0, size * 0.34, 0, Math.PI * 2);
                c.stroke();

                c.font = "bold 38px monospace";
                c.fillStyle = "#ff2a55";
                c.textAlign = "center";
                c.textBaseline = "middle";
                c.fillText("B", 0, 2);
            }
            c.restore();
        }

        function drawPlayerCharacter(c, isWinning, time, index) {
            c.save();
            const baseColor = activeBonusMode === 'CASCADING_WILDS'
                ? "#c084fc"
                : (activeBonusMode === 'STICKY_WILDS' ? "#ffb703" : (index % 2 === 0 ? "#ff0055" : "#00f0ff"));
            c.strokeStyle = baseColor;
            c.shadowColor = baseColor;
            c.shadowBlur = 10;
            c.lineWidth = 4;

            const headBob = Math.sin(time * 4 + index) * 3;
            c.beginPath();
            c.moveTo(canvasWidth / 2 - 120, canvasHeight);
            c.quadraticCurveTo(canvasWidth / 2 - 90, canvasHeight - 90, canvasWidth / 2 - 60, canvasHeight - 100);
            c.lineTo(canvasWidth / 2 + 60, canvasHeight - 100);
            c.quadraticCurveTo(canvasWidth / 2 + 90, canvasHeight - 90, canvasWidth / 2 + 120, canvasHeight);
            c.stroke();

            c.fillStyle = "rgba(2, 2, 8, 0.4)";
            c.beginPath();
            c.arc(canvasWidth / 2, canvasHeight - 160 + headBob, 40, 0, Math.PI * 2);
            c.fill();
            c.stroke();

            c.strokeStyle = isWinning ? "#39ff14" : "#ffb703";
            c.shadowColor = isWinning ? "#39ff14" : "#ffb703";
            c.beginPath();
            c.rect(canvasWidth / 2 - 25, canvasHeight - 170 + headBob, 50, 15);
            c.stroke();
            c.restore();
        }

        for (let i = 0; i < TOTAL_LAYERS; i++) {
            const dynCanvas = document.createElement('canvas');
            dynCanvas.width = canvasWidth;
            dynCanvas.height = canvasHeight;
            const dynCtx = dynCanvas.getContext('2d');
            const texture = new THREE.CanvasTexture(dynCanvas);
            const material = new THREE.MeshBasicMaterial({ map: texture, transparent: true, depthWrite: false });
            const screenMesh = new THREE.Mesh(new THREE.PlaneGeometry(60, 60), material);
            screenMesh.position.set(0, 5, -i * 20);
            scene.add(screenMesh);
            textures.push({ canvas: dynCanvas, ctx: dynCtx, threeTexture: texture });
            meshes.push(screenMesh);
        }

        // --- AUDIO ---
        let audioCtx = null;
        let isMuted = false;
        function initAudio() {
            if (!audioCtx) audioCtx = new (window.AudioContext || window.webkitAudioContext)();
            if (audioCtx.state === 'suspended') audioCtx.resume();
        }
        function playFx(freq, type, duration, vol = 0.14) {
            if (isMuted) return;
            initAudio();
            try {
                const osc = audioCtx.createOscillator();
                const gain = audioCtx.createGain();
                osc.type = type;
                osc.frequency.setValueAtTime(freq, audioCtx.currentTime);
                gain.gain.setValueAtTime(vol, audioCtx.currentTime);
                gain.gain.exponentialRampToValueAtTime(0.001, audioCtx.currentTime + duration);
                osc.connect(gain);
                gain.connect(audioCtx.destination);
                osc.start();
                osc.stop(audioCtx.currentTime + duration);
            } catch (e) {}
        }

        document.getElementById('audioBtn').addEventListener('click', function(e) {
            e.stopPropagation();
            initAudio();
            isMuted = !isMuted;
            this.innerText = isMuted ? "🔇 OFF" : "🔊 ON";
        });

        // --- FLIGHT & CHEST SYSTEM ---
        let forwardProgress = 0;
        let targetForwardProgress = 0;
        let isSpinningRound = false;
        let activeSpinOrder = [0, 1, 2];
        let isReelsCascading = false;

        function clearDepthBeams() {
            while (depthLineGroup.children.length > 0) {
                const obj = depthLineGroup.children[0];
                depthLineGroup.remove(obj);
                if (obj.geometry) obj.geometry.dispose();
                if (obj.material) {
                    if (obj.material.map) obj.material.map.dispose();
                    obj.material.dispose();
                }
            }
            active3DLines = [];
            flyingSprites = [];
        }

        function create3DDepthBeam(row, col) {
            const localX = (col - 1) * 20;
            const localY = (1 - row) * 20;
            const frontMesh = meshes[activeSpinOrder[0]];
            const midMesh   = meshes[activeSpinOrder[1]];
            const backMesh  = meshes[activeSpinOrder[2]];

            const pFront = new THREE.Vector3(localX * frontMesh.scale.x + frontMesh.position.x, localY * frontMesh.scale.y + frontMesh.position.y, frontMesh.position.z + 0.5);
            const pMid   = new THREE.Vector3(localX * midMesh.scale.x + midMesh.position.x,     localY * midMesh.scale.y + midMesh.position.y,     midMesh.position.z);
            const pBack  = new THREE.Vector3(localX * backMesh.scale.x + backMesh.position.x,   localY * backMesh.scale.y + backMesh.position.y,   backMesh.position.z - 0.5);

            const path = new THREE.CatmullRomCurve3([pFront, pMid, pBack]);
            const outerBeam = new THREE.Mesh(
                new THREE.TubeGeometry(path, 32, 1.35, 12, false),
                new THREE.MeshBasicMaterial({ color: 0x39ff14, transparent: true, opacity: 0.7, depthTest: false, blending: THREE.AdditiveBlending })
            );
            outerBeam.renderOrder = 999;

            const innerBeam = new THREE.Mesh(
                new THREE.TubeGeometry(path, 32, 0.45, 10, false),
                new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.95, depthTest: false, blending: THREE.AdditiveBlending })
            );
            innerBeam.renderOrder = 1000;

            depthLineGroup.add(outerBeam);
            depthLineGroup.add(innerBeam);
            active3DLines.push(outerBeam, innerBeam);
        }

        function getDomElementWorldPos3D(elementId, targetZ = 12) {
            const el = document.getElementById(elementId);
            const rect = el.getBoundingClientRect();
            const centerX = rect.left + rect.width * 0.5;
            const centerY = rect.top + rect.height * 0.5;

            const ndcX = (centerX / window.innerWidth) * 2 - 1;
            const ndcY = -(centerY / window.innerHeight) * 2 + 1;

            const vec = new THREE.Vector3(ndcX, ndcY, 0.5);
            vec.unproject(camera);
            const dir = vec.sub(camera.position).normalize();
            const dist = (targetZ - camera.position.z) / dir.z;
            return camera.position.clone().add(dir.multiplyScalar(dist));
        }

        function getCellWorldPos3D(depthIdx, r, c, zOffset = 1) {
            const mesh = meshes[activeSpinOrder[depthIdx]];
            const localX = (c - 1) * 20;
            const localY = (1 - r) * 20;
            return new THREE.Vector3(
                localX * mesh.scale.x + mesh.position.x,
                localY * mesh.scale.y + mesh.position.y,
                mesh.position.z + zOffset
            );
        }

        function chompChestCard(cardId, chestKey) {
            const card = document.getElementById(cardId);
            card.classList.remove('gobble-chomp');
            void card.offsetWidth;
            card.classList.add('gobble-chomp');

            triggerChestLidOpen(chestKey, 1400);

            setTimeout(() => {
                card.classList.remove('gobble-chomp');
            }, 350);
        }

        function spawn3DFlightSprite({ mode, mainText, subText, borderColor, startPos, midPos, targetElId, fixedTargetPos, delaySec, onArrive }) {
            const badgeCanvas = document.createElement('canvas');
            badgeCanvas.width = 512;
            badgeCanvas.height = 192;
            const ctx = badgeCanvas.getContext('2d');

            ctx.fillStyle = 'rgba(4, 6, 18, 1.0)';
            ctx.strokeStyle = borderColor;
            ctx.lineWidth = 12;
            ctx.shadowColor = borderColor;
            ctx.shadowBlur = 24;
            ctx.beginPath();
            ctx.roundRect(16, 16, 480, 160, 28);
            ctx.fill();
            ctx.stroke();

            ctx.shadowBlur = 12;
            ctx.font = 'bold 68px monospace';
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            ctx.lineWidth = 6;
            ctx.strokeStyle = '#020308';
            ctx.strokeText(mainText, 256, subText ? 76 : 96);

            ctx.fillStyle = borderColor;
            ctx.fillText(mainText, 256, subText ? 76 : 96);

            if (subText) {
                ctx.font = 'bold 28px monospace';
                ctx.lineWidth = 4;
                ctx.strokeText(subText, 256, 136);
                ctx.fillStyle = '#ffffff';
                ctx.fillText(subText, 256, 136);
            }

            const tex = new THREE.CanvasTexture(badgeCanvas);
            const mat = new THREE.SpriteMaterial({ map: tex, transparent: true, opacity: 1.0, depthTest: false, fog: false });
            const sprite = new THREE.Sprite(mat);
            sprite.position.copy(startPos);
            sprite.scale.set(5, 1.875, 1);
            sprite.renderOrder = 1200;
            depthLineGroup.add(sprite);

            flyingSprites.push({
                mode,
                sprite,
                startPos: startPos.clone(),
                midPos: midPos ? midPos.clone() : null,
                targetElId,
                fixedTargetPos: fixedTargetPos ? fixedTargetPos.clone() : null,
                elapsed: -delaySec,
                done: false,
                onArrive
            });
        }

        function setControlsLocked(locked) {
            spinBtn.disabled = locked;
            forceCascadeBtn.disabled = locked;
            forceRedBBtn.disabled = locked;
            betDownBtn.disabled = locked || freeSpinsRemaining > 0;
            betUpBtn.disabled = locked || freeSpinsRemaining > 0;
        }

        function getLayerZ(meshIdx, progress) {
            let z = (-meshIdx * 20 + progress) % (TOTAL_LAYERS * 20);
            if (z > 10) z -= (TOTAL_LAYERS * 20);
            return z;
        }

        async function triggerSpin(forceMode = null) {
            if (isSpinningRound) return;

            const currentBet = betLevelsCents[currentBetIdx];
            if (freeSpinsRemaining === 0 && balanceCents < currentBet) {
                winEl.innerText = "INSUFFICIENT FUNDS";
                return;
            }

            if (!paytablePanel.classList.contains('minimized')) {
                paytablePanel.classList.add('minimized');
                ptToggleBtn.classList.remove('active');
            }

            isSpinningRound = true;
            initAudio();
            clearDepthBeams();
            setControlsLocked(true);

            if (freeSpinsRemaining === 0) {
                preSpinBalanceCents = balanceCents - currentBet;
                creditEl.innerText = formatMoney(preSpinBalanceCents);
            } else {
                preSpinBalanceCents = balanceCents;
            }
            winEl.innerText = freeSpinsRemaining > 0 ? "FREE SPINNING..." : "SPINNING...";

            activeRoundPayload = await fetchSpinOutcome(currentBet, forceMode);
            document.getElementById('roundIdDisplay').innerText = activeRoundPayload.roundId.slice(-6);

            targetForwardProgress += 20;

            const depthList = [];
            for (let i = 0; i < TOTAL_LAYERS; i++) {
                depthList.push({ index: i, finalZ: getLayerZ(i, targetForwardProgress) });
            }
            depthList.sort((a, b) => b.finalZ - a.finalZ);
            activeSpinOrder = depthList.map(item => item.index);

            const COLUMN_STEP_SEC = 0.32;
            const INITIAL_SPIN_SEC = 0.44;

            const deployedMap = {};
            (activeRoundPayload.redBDeployedWilds || []).forEach(w => {
                deployedMap[`${w.layerIdx}_${w.r}_${w.c}`] = true;
            });

            activeSpinOrder.forEach((meshIdx, logicalDepthIdx) => {
                const state = layerStates[meshIdx];
                const srvLayer = activeRoundPayload.layers[logicalDepthIdx];
                state.serverLayerData = srvLayer;

                const initialGrid = srvLayer.grid.map((rowArr, r) =>
                    rowArr.map((cellVal, c) => deployedMap[`${logicalDepthIdx}_${r}_${c}`] ? Math.floor(Math.random() * 5) : cellVal)
                );

                state.targetSymbols = initialGrid;
                state.multipliers = { ...srvLayer.wildMultipliers };
                state.activePaylines = srvLayer.paylines;
                state.hasWin = false;
                state.reelsStopped = [false, false, false];

                const baseIdx = logicalDepthIdx * 3;
                state.reelTimers = [
                    INITIAL_SPIN_SEC + (baseIdx + 0) * COLUMN_STEP_SEC,
                    INITIAL_SPIN_SEC + (baseIdx + 1) * COLUMN_STEP_SEC,
                    INITIAL_SPIN_SEC + (baseIdx + 2) * COLUMN_STEP_SEC
                ];

                state.stage = 'SPINNING';
                state.wildsToResolve = [];
                state.currentWildIdx = 0;
                state.wildStates = {};
            });

            isReelsCascading = true;
        }

        spinBtn.addEventListener('click', (e) => { e.stopPropagation(); triggerSpin(null); });
        forceCascadeBtn.addEventListener('click', (e) => { e.stopPropagation(); triggerSpin('3D_CASCADE'); });
        forceRedBBtn.addEventListener('click', (e) => { e.stopPropagation(); triggerSpin('RED_B_TRIGGER'); });

        function jumbleColumn(state, col) {
            for (let r = 0; r < 3; r++) {
                if (col === 1 && r === 1) continue;
                const key = `${r}_${col}`;
                if (state.stickyCells && state.stickyCells[key]) {
                    state.symbols[r][col] = 5;
                    continue;
                }
                state.symbols[r][col] = Math.floor(Math.random() * TOTAL_SYMBOLS);
            }
        }

        function lockColumn(state, col) {
            for (let r = 0; r < 3; r++) {
                if (col === 1 && r === 1) continue;
                state.symbols[r][col] = state.targetSymbols[r][col];
            }
        }

        function onAllNineColumnsLanded() {
            isReelsCascading = false;

            const deployedWilds = activeRoundPayload.redBDeployedWilds || [];
            const missedBs = activeRoundPayload.missedRedBs || [];

            if (deployedWilds.length > 0) {
                winEl.innerText = "RED 'B' VAULT UNLEASHED!";
                playFx(587.33, 'square', 0.35, 0.26);

                let landedWildCount = 0;
                const vaultStartPos = getDomElementWorldPos3D('topRedBChestHud', 12);
                let remainingInVault = deployedWilds.length;

                deployedWilds.forEach((wInfo, idx) => {
                    const targetWorldPos = getCellWorldPos3D(wInfo.layerIdx, wInfo.r, wInfo.c, 2);

                    spawn3DFlightSprite({
                        mode: 'WILD_FROM_TOP_CHEST',
                        mainText: `WILD x${wInfo.multiplier}`,
                        subText: `SECTION ${wInfo.layerIdx + 1}`,
                        borderColor: '#ff2a55',
                        startPos: vaultStartPos,
                        midPos: null,
                        targetElId: null,
                        fixedTargetPos: targetWorldPos,
                        delaySec: idx * 0.45,
                        onArrive: () => {
                            remainingInVault = Math.max(0, remainingInVault - 1);
                            topChestBCount = remainingInVault;
                            document.getElementById('redBCountText').innerText = `${topChestBCount} WILD${topChestBCount === 1 ? '' : 'S'}`;
                            chompChestCard('topRedBChestHud', 'top');
                            playFx(440 + landedWildCount * 95, 'square', 0.18, 0.25);

                            const meshIdx = activeSpinOrder[wInfo.layerIdx];
                            const st = layerStates[meshIdx];
                            st.symbols[wInfo.r][wInfo.c] = 5;
                            st.multipliers[`${wInfo.r}_${wInfo.c}`] = wInfo.multiplier;
                            st.wildStates[`${wInfo.r}_${wInfo.c}`] = 'SETTLING';

                            landedWildCount++;
                            if (landedWildCount >= deployedWilds.length) {
                                setTimeout(() => evaluateAndCollectWins(), 550);
                            }
                        }
                    });
                });
                return;
            }

            if (missedBs.length > 0) {
                winEl.innerText = "COLLECTING RED 'B's...";
                let collectedBs = 0;
                let runningBCount = Math.max(0, activeRoundPayload.topChestBCount - missedBs.length);

                missedBs.forEach((bPos, idx) => {
                    const startPos = getCellWorldPos3D(bPos.layerIdx, bPos.r, bPos.c, 1);
                    spawn3DFlightSprite({
                        mode: 'REDB_TO_TOP_CHEST',
                        mainText: "+1 RED 'B'",
                        subText: "VAULT CHARGE",
                        borderColor: '#ff2a55',
                        startPos,
                        midPos: null,
                        targetElId: 'topRedBChestHud',
                        fixedTargetPos: null,
                        delaySec: idx * 0.30,
                        onArrive: () => {
                            runningBCount++;
                            topChestBCount = runningBCount;
                            document.getElementById('redBCountText').innerText = `${topChestBCount} WILD${topChestBCount === 1 ? '' : 'S'}`;
                            chompChestCard('topRedBChestHud', 'top');
                            playFx(620 + collectedBs * 80, 'triangle', 0.16, 0.22);

                            collectedBs++;
                            if (collectedBs >= missedBs.length) {
                                setTimeout(() => evaluateAndCollectWins(), 300);
                            }
                        }
                    });
                });
                return;
            }

            setTimeout(() => evaluateAndCollectWins(), 300);
        }

        function evaluateAndCollectWins() {
            activeSpinOrder.forEach((meshIdx, depthIdx) => {
                const state = layerStates[meshIdx];
                const srvLayer = activeRoundPayload.layers[depthIdx];
                state.symbols = srvLayer.grid;
                state.multipliers = srvLayer.wildMultipliers;
                state.activePaylines = srvLayer.paylines;
                state.hasWin = srvLayer.paylines.length > 0;
                state.stage = 'DONE';
                Object.keys(srvLayer.wildMultipliers).forEach(k => {
                    state.wildStates[k] = 'SETTLING';
                });
            });

            const cascades = activeRoundPayload.crossLayerMatches || [];
            cascades.forEach(({ r, c }) => create3DDepthBeam(r, c));

            const winEvents = [];

            activeSpinOrder.forEach((meshIdx, depthIdx) => {
                const mesh = meshes[meshIdx];
                const srvLayer = activeRoundPayload.layers[depthIdx];
                const layerLabel = depthIdx === 0 ? "FRONT" : (depthIdx === 1 ? "MID" : "BACK");

                srvLayer.paylines.forEach(pl => {
                    let localX = 0, localY = 0;
                    if (pl.line === 'top') localY = 20;
                    else if (pl.line === 'bottom') localY = -20;
                    else if (pl.line === 'left') localX = -20;
                    else if (pl.line === 'right') localX = 20;

                    const startPos = new THREE.Vector3(
                        localX * mesh.scale.x + mesh.position.x,
                        localY * mesh.scale.y + mesh.position.y,
                        mesh.position.z + 1
                    );
                    winEvents.push({
                        winCents: pl.winCents,
                        subLabel: `${layerLabel} (${pl.line.toUpperCase()})`,
                        startPos
                    });
                });
            });

            const backMesh = meshes[activeSpinOrder[2]];
            cascades.forEach(({ r, c, winCents, multiplier }) => {
                const localX = (c - 1) * 20;
                const localY = (1 - r) * 20;
                const startPos = new THREE.Vector3(
                    localX * backMesh.scale.x + backMesh.position.x,
                    localY * backMesh.scale.y + backMesh.position.y,
                    backMesh.position.z + 1
                );
                const multTag = multiplier > 1 ? ` x${multiplier}` : "";
                winEvents.push({
                    winCents,
                    subLabel: `3D CASCADE${multTag}`,
                    startPos
                });
            });

            if (winEvents.length === 0) {
                finishRound(false);
                return;
            }

            playFx(659.25, 'triangle', 0.5, 0.28);
            winEl.innerText = "WINS INCOMING...";

            const totalItems = winEvents.length;
            let collectedCount = 0;
            let gobbledTallyCents = 0;

            winEvents.forEach((ev, idx) => {
                const isMobile = window.innerWidth <= 768;
                const spacingX = isMobile ? 9.5 : 14.5;
                const offsetX = (idx - (totalItems - 1) / 2) * spacingX;
                const offsetY = (idx % 2 === 0 ? 4.5 : -2.5);
                const frontShowcasePos = new THREE.Vector3(offsetX, offsetY, 12);

                const isBigWin = ev.winCents >= 8;
                const targetChestId = isBigWin ? 'midPurpleChestHud' : 'botGoldChestHud';
                const badgeColor = isBigWin ? '#c084fc' : '#39ff14';
                const chestTierTag = isBigWin ? "GRAND CHEST (£0.10+)" : ev.subLabel;

                spawn3DFlightSprite({
                    mode: 'WIN_TO_CHEST',
                    mainText: `+${formatMoney(ev.winCents)}`,
                    subText: chestTierTag,
                    borderColor: badgeColor,
                    startPos: ev.startPos,
                    midPos: frontShowcasePos,
                    targetElId: targetChestId,
                    fixedTargetPos: null,
                    delaySec: idx * 0.52,
                    onArrive: () => {
                        gobbledTallyCents += ev.winCents;
                        winEl.innerText = `+${formatMoney(gobbledTallyCents)}`;

                        if (isBigWin) {
                            chompChestCard('midPurpleChestHud', 'mid');
                            playFx(392 + collectedCount * 90, 'sawtooth', 0.22, 0.26);
                        } else {
                            chompChestCard('botGoldChestHud', 'bot');
                            playFx(520 + collectedCount * 110, 'square', 0.18, 0.24);
                        }

                        collectedCount++;
                        if (collectedCount >= totalItems) {
                            setTimeout(() => {
                                balanceCents = activeRoundPayload.balanceCents;
                                creditEl.innerText = formatMoney(balanceCents);
                                creditEl.classList.remove('balance-pop');
                                void creditEl.offsetWidth;
                                creditEl.classList.add('balance-pop');
                                playFx(880, 'triangle', 0.45, 0.28);

                                setTimeout(() => {
                                    creditEl.classList.remove('balance-pop');
                                    finishRound(cascades.length > 0);
                                }, 700);
                            }, 400);
                        }
                    }
                });
            });
        }

        function finishRound(hadCascade = false) {
            balanceCents = activeRoundPayload.balanceCents;
            smallChestFillPct = activeRoundPayload.smallChestFillPct;
            purpleChestFillPct = activeRoundPayload.purpleChestFillPct;
            topChestBCount = activeRoundPayload.topChestBCount;
            activeBonusMode = activeRoundPayload.activeBonusMode;
            freeSpinsRemaining = activeRoundPayload.freeSpinsRemaining;
            stickyWildsState = activeRoundPayload.stickyWilds || [{}, {}, {}];

            activeSpinOrder.forEach((meshIdx, depthIdx) => {
                layerStates[meshIdx].stickyCells = activeBonusMode === 'STICKY_WILDS'
                    ? (stickyWildsState[depthIdx] || {})
                    : {};
            });

            creditEl.innerText = formatMoney(balanceCents);
            updateAllChestUI();

            if (activeRoundPayload.totalWinCents > 0) {
                const suffix = hadCascade ? " (3D!)" : "";
                winEl.innerText = `${formatMoney(activeRoundPayload.totalWinCents)}${suffix}`;
            } else {
                winEl.innerText = formatMoney(0);
            }

            if (activeRoundPayload.triggeredBonusType) {
                playFx(523.25, 'square', 0.25, 0.25);
                setTimeout(() => playFx(659.25, 'square', 0.25, 0.25), 220);
                setTimeout(() => playFx(783.99, 'square', 0.5, 0.3), 440);

                const titleEl = document.getElementById('bonusSplashTitle');
                const descEl = document.getElementById('bonusSplashDesc');
                if (activeRoundPayload.triggeredBonusType === 'CASCADING_WILDS') {
                    titleEl.innerText = "PURPLE GRAND CHEST POPPED!";
                    descEl.innerHTML = "<strong>10 CASCADING WILD FREE SPINS!</strong><br>Full rows flood with Multiplier Wilds on every spin!";
                } else {
                    titleEl.innerText = "GOLD MYSTERY CHEST POPPED!";
                    descEl.innerHTML = "<strong>10 STICKY WILD FREE SPINS!</strong><br>Every Wild (W) locks in place across all 3 dimensions!";
                }
                document.getElementById('bonusSplashModal').style.display = 'flex';
            } else if (activeRoundPayload.bonusEnded) {
                winEl.innerText = "BONUS COMPLETE!";
            }

            isSpinningRound = false;
            setControlsLocked(false);
        }

        // --- RENDER LOOP ---
        const clock = new THREE.Clock();

        function animate() {
            requestAnimationFrame(animate);
            const delta = Math.min(clock.getDelta(), 0.05);
            const time = clock.getElapsedTime();

            cabinetGlow.color.set(
                activeBonusMode === 'CASCADING_WILDS' ? '#c084fc' : (activeBonusMode === 'STICKY_WILDS' ? '#ffb703' : '#ff0055')
            );

            forwardProgress += (targetForwardProgress - forwardProgress) * Math.min(1, delta * 5);
            camera.rotation.y += (targetRotationY - camera.rotation.y) * Math.min(1, delta * 5);
            camera.rotation.x += (targetRotationX - camera.rotation.x) * Math.min(1, delta * 5);

            for (let i = 0; i < TOTAL_LAYERS; i++) {
                const wrappedZ = getLayerZ(i, forwardProgress);
                meshes[i].position.z = wrappedZ;
                const scaleFactor = Math.max(0.05, 1 + (wrappedZ / 50));
                meshes[i].scale.set(scaleFactor, scaleFactor, 1);
            }

            if (active3DLines.length > 0) {
                const pulse = 0.5 + Math.sin(time * 9) * 0.35;
                for (let i = 0; i < active3DLines.length; i += 2) {
                    if (active3DLines[i]) active3DLines[i].material.opacity = pulse * 0.75;
                    if (active3DLines[i + 1]) active3DLines[i + 1].material.opacity = 0.8 + pulse * 0.2;
                }
            }

            if (flyingSprites.length > 0) {
                flyingSprites.forEach(item => {
                    if (item.done) return;
                    item.elapsed += delta;
                    if (item.elapsed < 0) return;

                    const t = item.elapsed;

                    if (item.mode === 'WIN_TO_CHEST') {
                        const targetPos = getDomElementWorldPos3D(item.targetElId, 12);
                        if (t < 1.00) {
                            const p = 1 - Math.pow(1 - (t / 1.00), 3);
                            item.sprite.position.lerpVectors(item.startPos, item.midPos, p);
                            const w = 5 + p * 15;
                            item.sprite.scale.set(w, w * 0.375, 1);
                        } else if (t < 2.20) {
                            const pulse = 1 + Math.sin((t - 1.00) * 12) * 0.06;
                            item.sprite.position.copy(item.midPos);
                            item.sprite.scale.set(20 * pulse, 7.5 * pulse, 1);
                        } else if (t < 3.40) {
                            const p = (t - 2.20) / 1.20;
                            const easeIn = p * p;
                            item.sprite.position.lerpVectors(item.midPos, targetPos, easeIn);
                            item.sprite.position.y += Math.sin(p * Math.PI) * 5.0;
                            const w = Math.max(1.2, 20 * (1 - easeIn * 0.9));
                            item.sprite.scale.set(w, w * 0.375, 1);
                        } else {
                            item.done = true;
                            item.sprite.visible = false;
                            if (item.onArrive) item.onArrive();
                        }
                    } else if (item.mode === 'REDB_TO_TOP_CHEST') {
                        const targetPos = getDomElementWorldPos3D(item.targetElId, 12);
                        if (t < 1.10) {
                            const p = t / 1.10;
                            const ease = p * p;
                            item.sprite.position.lerpVectors(item.startPos, targetPos, ease);
                            item.sprite.position.y += Math.sin(p * Math.PI) * 4.0;
                            const w = Math.max(1.5, 11 * (1 - ease * 0.75));
                            item.sprite.scale.set(w, w * 0.375, 1);
                        } else {
                            item.done = true;
                            item.sprite.visible = false;
                            if (item.onArrive) item.onArrive();
                        }
                    } else if (item.mode === 'WILD_FROM_TOP_CHEST') {
                        if (t < 1.05) {
                            const p = 1 - Math.pow(1 - (t / 1.05), 3);
                            item.sprite.position.lerpVectors(item.startPos, item.fixedTargetPos, p);
                            item.sprite.position.y += Math.sin(p * Math.PI) * 5.5;
                            const w = 4 + Math.sin(p * Math.PI) * 9;
                            item.sprite.scale.set(w, w * 0.375, 1);
                        } else {
                            item.done = true;
                            item.sprite.visible = false;
                            if (item.onArrive) item.onArrive();
                        }
                    }
                });
            }

            if (isReelsCascading) {
                if (Math.random() < 0.22) playFx(160 + Math.random() * 50, 'sawtooth', 0.03, 0.03);

                let allNineStopped = true;
                activeSpinOrder.forEach((meshIdx, depthIdx) => {
                    const state = layerStates[meshIdx];
                    for (let c = 0; c < 3; c++) {
                        if (!state.reelsStopped[c]) {
                            allNineStopped = false;
                            state.reelTimers[c] -= delta;
                            if (state.reelTimers[c] <= 0) {
                                state.reelsStopped[c] = true;
                                lockColumn(state, c);
                                const globalColIdx = depthIdx * 3 + c;
                                playFx(260 + globalColIdx * 38, 'square', 0.14, 0.18);
                                winEl.innerText = `S${depthIdx + 1} · C${c + 1}`;
                            } else {
                                jumbleColumn(state, c);
                            }
                        }
                    }
                });

                if (allNineStopped) {
                    onAllNineColumnsLanded();
                }
            }

            for (let i = 0; i < TOTAL_LAYERS; i++) {
                const state = layerStates[i];
                const tObj = textures[i];
                const c = tObj.ctx;

                c.clearRect(0, 0, canvasWidth, canvasHeight);
                c.strokeStyle = activeBonusMode === 'CASCADING_WILDS'
                    ? "#c084fc"
                    : (activeBonusMode === 'STICKY_WILDS' ? "#ffb703" : (i % 2 === 0 ? "#ff0055" : "#00f0ff"));
                c.lineWidth = 12;
                c.strokeRect(20, 20, canvasWidth - 40, canvasHeight - 40);

                const step = canvasWidth / 3;
                for (let col = 0; col < 3; col++) {
                    const colIsRolling = !state.reelsStopped[col];
                    for (let row = 0; row < 3; row++) {
                        if (col === 1 && row === 1) continue;
                        const symX = (col * step) + (step / 2);
                        const symY = (row * step) + (step / 2);
                        const symType = state.symbols[row][col];
                        const coordKey = `${row}_${col}`;
                        const isSticky = !!(state.stickyCells && state.stickyCells[coordKey]);
                        const symbolStage = (symType === 5 && state.wildStates[coordKey]) ? state.wildStates[coordKey] : 'IDLE';
                        const activeMult = (symType === 5 && (state.multipliers[coordKey] || state.stickyCells[coordKey]))
                            ? (state.multipliers[coordKey] || state.stickyCells[coordKey])
                            : null;
                        drawVectorSymbol(c, symType, symX, symY, 75, activeMult, symbolStage, state.rollingDisplayMult, colIsRolling, isSticky);
                    }
                }

                const isLayerSettled = state.reelsStopped.every(Boolean);
                drawPlayerCharacter(c, isLayerSettled && state.hasWin, time, i);

                if (isLayerSettled && state.hasWin) {
                    c.save();
                    c.strokeStyle = '#39ff14';
                    c.shadowColor = '#39ff14';
                    c.shadowBlur = 20;
                    c.lineWidth = 8;
                    c.globalAlpha = Math.abs(Math.sin(time * 8));

                    state.activePaylines.forEach(p => {
                        if (p.line === 'top') {
                            c.beginPath(); c.moveTo(35, step/2); c.lineTo(canvasWidth-35, step/2); c.stroke();
                        } else if (p.line === 'bottom') {
                            c.beginPath(); c.moveTo(35, canvasHeight - step/2); c.lineTo(canvasWidth-35, canvasHeight - step/2); c.stroke();
                        } else if (p.line === 'left') {
                            c.beginPath(); c.moveTo(step/2, 35); c.lineTo(step/2, canvasHeight-35); c.stroke();
                        } else if (p.line === 'right') {
                            c.beginPath(); c.moveTo(canvasWidth - step/2, 35); c.lineTo(canvasWidth - step/2, canvasHeight-35); c.stroke();
                        }
                    });
                    c.restore();
                }

                tObj.threeTexture.needsUpdate = true;
            }

            renderer.render(scene, camera);
        }

        window.addEventListener('resize', () => {
            camera.aspect = window.innerWidth / window.innerHeight;
            camera.updateProjectionMatrix();
            renderer.setSize(window.innerWidth, window.innerHeight);
        });

        initRgsSession();
        animate();
    </script>
</body>
</html>
