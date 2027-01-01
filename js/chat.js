// Text chat: the lines on screen, the box you type in, and the button that counts what you've missed.
import { G } from './play.js';
import { HUES, online, chat } from './net.js';
const $ = q => document.querySelector(q), box = $('#chat'), lines = $('#lines'), row = $('#chat .nm'), input = $('#chat input'), badge = $('#bChat i'), finger = matchMedia('(pointer:coarse)'); let missed = 0;
const count = () => { badge.hidden = !missed; badge.textContent = missed > 9 ? '9+' : missed; }, bottom = () => { lines.scrollTop = lines.scrollHeight; };
G.heard = (name, tint, words, mine) => { // somebody said something, perhaps you
  const stay = box.classList.contains('on') && lines.scrollTop + lines.clientHeight < lines.scrollHeight - 30, d = document.createElement('div'), i = document.createElement('i'), b = document.createElement('b'); i.className = 'hue'; i.style.background = '#' + (HUES[tint] ?? HUES[0]).toString(16).padStart(6, '0'); b.textContent = name; d.append(i, b, ' ' + words); lines.append(d); while (lines.children.length > 60) lines.firstChild.remove();
  setTimeout(() => d.classList.add('old'), 9000 + words.length * 50); if (!stay) bottom(); if (!mine && !box.classList.contains('on')) { missed++; count(); }
};
export function shut() { if (row.hidden) return; row.hidden = true; box.classList.remove('on'); if (!input.value.trim()) input.value = ''; input.blur(); bottom(); }
function show() { missed = 0; count(); row.hidden = false; box.classList.add('on'); input.focus({ preventScroll: true }); bottom(); }
G.onChat = key => { if (online()) return row.hidden ? show() : shut(); if (!key) G.offline?.(); }; // from the keyboard it only opens when there's somebody to talk to
function send() { if (!input.value.trim()) return shut(); if (!chat(input.value)) return; input.value = ''; if (!finger.matches) shut(); } // on a phone the keyboard stays up for the next one
$('#bChat').onclick = () => G.onChat(); $('#chat .btn').onclick = send; box.addEventListener('mousedown', e => { if (e.target !== input) e.preventDefault(); }); // tapping Send keeps the keyboard up
box.addEventListener('keydown', e => { e.stopPropagation(); if (e.isComposing) return; if (e.key === 'Enter') { e.preventDefault(); if (!e.repeat) send(); } if (e.key === 'Escape') shut(); }); // typing doesn't drive the game
input.addEventListener('blur', () => setTimeout(() => { if (document.activeElement !== input) shut(); }, 120));
