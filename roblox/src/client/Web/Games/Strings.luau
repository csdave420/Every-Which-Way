--!nocheck
-- Lines and ribbons
-- Made from the web game by tools/port. Change the original or the tool, not this file.
local Web = script.Parent.Parent
local W_core = require(Web.Core)
local W_stage = require(Web.Stage)
local THREE, mat, scene = W_core.THREE, W_core.mat, W_stage.scene
local M = {}
local NQ, V3, n, line, a, b, NS, d, p, m, q, col
local was, geo, s, up, strand, endStrands
function strand(f, c, px, eye)
	if n >= NS then
		return
	end
	col:set(c)
	f(0, a)
	for k = 0, NQ - 1e-6 do
		f((k + 1) / NQ, b)
		d:subVectors(b, a)
		local len = d:length()
		local i = n * NQ + k
		p:addVectors(a, b):multiplyScalar(0.5)
		local w = math.max(0.012, eye:distanceTo(p) * 0.0011 * px * 2)
		if len > 0.0001 then
			q:setFromUnitVectors(up, d:divideScalar(len))
		end
		line:setMatrixAt(i, m:compose(p, q, s:set(w, math.max(len, 0.001) * 1.02, w)))
		line:setColorAt(i, col)
		a:copy(b)
	end
	n += 1
end
M.strand = strand
function endStrands()
	for i = n * NQ, was * NQ - 1e-6 do
		line:setMatrixAt(i, m:makeScale(0, 0, 0))
	end
	was = n
	n = 0
end
M.endStrands = endStrands
NS = 64
NQ = 8
V3 = THREE.Vector3
geo = THREE.BoxGeometry.new(1, 1, 1)
line = THREE.InstancedMesh.new(geo, mat, NS * NQ)
for i = 0, NS * NQ - 1e-6 do
	line:setMatrixAt(i, THREE.Matrix4.new():makeScale(0, 0, 0))
end
scene:add(line)
m = THREE.Matrix4.new()
q = THREE.Quaternion.new()
a = V3.new()
b = V3.new()
d = V3.new()
p = V3.new()
s = V3.new()
up = V3.new(0, 1, 0)
col = THREE.Color.new()
n = 0
was = 0
return M
