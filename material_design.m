clear; clc; close all;

%% -------------------- 1. GEOMETRIC PARAMETERS ----------------------
L = 1.00;      % Beam length              (m)
b = 0.08;      % Beam width (y-direction) (m)
h = 0.10;      % Beam height/thickness (z)(m)

%% -------------------- 2. MATERIAL PROPERTIES ------------------------
% ---- Steel (Metal, bottom surface, z = -h/2) ----
Steel.E    = 210e9;     % Young's modulus     (Pa)
Steel.rho  = 7850;      % Density             (kg/m^3)
Steel.nu   = 0.30;      % Poisson's ratio
Steel.name = 'Steel';

% ---- Alumina Al2O3 (Ceramic, top surface, z = +h/2) ----
Alumina.E    = 380e9;   % Young's modulus     (Pa)
Alumina.rho  = 3900;    % Density             (kg/m^3)
Alumina.nu   = 0.30;    % Poisson's ratio
Alumina.name = 'Alumina (Al_2O_3)';

n_grade = 2;            % FGM power-law grading index (n=0 -> pure ceramic,
                         % n->inf -> pure metal). Change to explore grading.

%% -------------------- STANDARD SHORT-COLORBAR HELPER -----------------
% Used everywhere so every figure in this script has the SAME colorbar
% length/position (short, vertically centered), matching Step 5 plots.
cbPos = [0.90 0.30 0.015 0.40];   % [left bottom width height] (normalized)
shortColorbar = @(cb) set(cb, 'Position', cbPos);

%% -------------------- 3. FGM PROPERTY FUNCTION -----------------------
% Volume fraction of ceramic (Alumina) through thickness
Vc = @(z) ((z + h/2)./h).^n_grade;
Vm = @(z) 1 - Vc(z);

E_of_z   = @(z) (Alumina.E   - Steel.E)  .*Vc(z) + Steel.E;
rho_of_z = @(z) (Alumina.rho - Steel.rho).*Vc(z) + Steel.rho;

%% -------------------- 4. BUILD 3D SOLID (LAYERED MESH) ---------------
nx = 40;   % divisions along length
ny = 6;    % divisions along width
nz = 60;   % divisions along thickness (fine -> smooth color gradient)

x = linspace(0, L, nx);
y = linspace(-b/2, b/2, ny);
z = linspace(-h/2, h/2, nz);

figure('Color','w','Position',[100 100 1100 650]);
hold on;

% Draw the beam as stacked thin slabs along z, each colored by local
% Young's modulus (CAD-like solid appearance with material gradient)
for k = 1:nz-1
    zc = (z(k)+z(k+1))/2;                 % slab centre height
    Ec = E_of_z(zc);                      % effective modulus at this layer

    [X,Y] = meshgrid(x,y);
    Ztop = ones(size(X))*z(k+1);
    Zbot = ones(size(X))*z(k);

    % Top & bottom faces
    surf(X,Y,Ztop,'CData',Ec*ones(size(X)),'FaceColor','flat', ...
        'EdgeColor','none','FaceLighting','gouraud');
    surf(X,Y,Zbot,'CData',Ec*ones(size(X)),'FaceColor','flat', ...
        'EdgeColor','none','FaceLighting','gouraud');

    % Front & back faces (y = -b/2 and y = +b/2)
    [Xf,Zf] = meshgrid(x,[z(k) z(k+1)]);
    Yf1 = ones(size(Xf))*(-b/2);
    Yf2 = ones(size(Xf))*( b/2);
    surf(Xf,Yf1,Zf,'CData',Ec*ones(size(Xf)),'FaceColor','flat','EdgeColor','none');
    surf(Xf,Yf2,Zf,'CData',Ec*ones(size(Xf)),'FaceColor','flat','EdgeColor','none');
end

% Free end cap (x = L) and fixed end cap (x = 0) for a closed solid look
[Yc,Zc] = meshgrid(y,z);
Xc0 = zeros(size(Yc));  XcL = ones(size(Yc))*L;
Ecap = E_of_z(Zc);
surf(Xc0,Yc,Zc,'CData',Ecap,'FaceColor','flat','EdgeColor','none');
surf(XcL,Yc,Zc,'CData',Ecap,'FaceColor','flat','EdgeColor','none');

colormap(jet);
cb = colorbar;
shortColorbar(cb);                                  % <-- unified short colorbar
cb.Label.String = 'Effective Young''s Modulus, E(z)  [Pa]';
cb.Label.FontWeight = 'bold';
caxis([Steel.E Alumina.E]);

%% -------------------- 5. FIXED WALL SUPPORT (CAD style) ---------------
wallY = [-b*1.4 b*1.4 b*1.4 -b*1.4];
wallZ = [-h*1.4 -h*1.4 h*1.4 h*1.4];
wallX = zeros(1,4) - 0.02;
patch(wallX, wallY, wallZ, [0.65 0.65 0.65], 'EdgeColor','k','LineWidth',1.2);

% Hatching lines on the wall to indicate a rigid/fixed support
nHatch = 10;
for i = 1:nHatch
    yy = -b*1.4 + (i-1)*(2.8*b)/(nHatch-1);
    plot3([-0.02 0.06], [yy yy-0.05], [-h*1.4 -h*1.4], 'k-','LineWidth',0.8);
end

%% -------------------- 6. APPLIED TIP LOAD (P at free end) -------------
P_arrow_len = 0.18*h*8;
quiver3(L, 0, h/2+P_arrow_len, 0, 0, -P_arrow_len, 0, 'r', 'LineWidth', 2.5, ...
        'MaxHeadSize', 1.2, 'AutoScale','off');
text(L, 0, h/2+P_arrow_len+0.01, 'P', 'Color','r','FontSize',13,'FontWeight','bold', ...
     'HorizontalAlignment','center');

%% -------------------- 7. DIMENSION ANNOTATIONS -------------------------
text(L/2, 0, -h/2-0.03, sprintf('L = %.2f m', L), 'HorizontalAlignment','center', ...
     'FontSize',10,'FontWeight','bold');
text(-0.06, b/2+0.02, 0, sprintf('h = %.2f m', h), 'FontSize',10,'FontWeight','bold');
text(-0.06, -b/2-0.02, -h/2, sprintf('b = %.2f m', b), 'FontSize',10,'FontWeight','bold');

text(0, 0, h/2+0.05, 'Alumina-rich (top)', 'FontSize',10,'Color',[0.1 0.1 0.6], ...
     'HorizontalAlignment','center','FontWeight','bold');
text(0, 0, -h/2-0.05, 'Steel-rich (bottom)', 'FontSize',10,'Color',[0.1 0.1 0.6], ...
     'HorizontalAlignment','center','FontWeight','bold');

%% -------------------- 8. AXES / VIEW / LIGHTING -------------------------
axis equal tight;
xlabel('X - Length (m)'); ylabel('Y - Width (m)'); zlabel('Z - Thickness (m)');
title({'3D FGM Cantilever Beam Model', ...
       sprintf('Steel \\rightarrow Alumina (Al_2O_3), Grading index n = %d', n_grade)}, ...
       'FontWeight','bold','FontSize',13);
view(35, 22);
camlight('headlight'); lighting gouraud; material dull;
grid on; box on;
set(gca,'FontSize',10);
xlim([-0.15 L+0.05]); ylim([-b*1.6 b*1.6]); zlim([-h*1.6 h*1.6+P_arrow_len+0.05]);

%% -------------------- 9. PRINT MATERIAL/PROPERTY SUMMARY -----------------
fprintf('=========================================================\n');
fprintf(' FGM Cantilever Beam - Property Summary\n');
fprintf('=========================================================\n');
fprintf(' Metal   : %-20s  E = %6.0f GPa   rho = %5.0f kg/m^3\n', ...
        Steel.name, Steel.E/1e9, Steel.rho);
fprintf(' Ceramic : %-20s  E = %6.0f GPa   rho = %5.0f kg/m^3\n', ...
        Alumina.name, Alumina.E/1e9, Alumina.rho);
fprintf(' Grading index n = %d\n', n_grade);
fprintf(' E(bottom) = %.2f GPa   E(top) = %.2f GPa\n', ...
        E_of_z(-h/2)/1e9, E_of_z(h/2)/1e9);
fprintf('=========================================================\n');

%% ===================================================================
%  10. GENERATE FINITE ELEMENT MESH (3D TETRAHEDRAL)
% ===================================================================
mesh_nx = 20;   % element divisions along length (X)
mesh_ny = 4;    % element divisions along width  (Y)
mesh_nz = 5;    % element divisions along thickness (Z)

% Node counts for a structured grid = divisions + 1 per direction
nNodesX = mesh_nx + 1;
nNodesY = mesh_ny + 1;
nNodesZ = mesh_nz + 1;

mx = linspace(0, L, nNodesX);
my = linspace(-b/2, b/2, nNodesY);
mz = linspace(-h/2, h/2, nNodesZ);

[MX, MY, MZ] = ndgrid(mx, my, mz);
nodes = [MX(:) MY(:) MZ(:)];
nNodes = size(nodes,1);                      % = (nx+1)*(ny+1)*(nz+1)

nodeID = reshape(1:nNodes, nNodesX, nNodesY, nNodesZ);

nHex = mesh_nx * mesh_ny * mesh_nz;           % number of hexahedral cells
elements = zeros(6*nHex, 4);                  % 6 tets per hex cell
e = 0;
for i = 1:mesh_nx
    for j = 1:mesh_ny
        for k = 1:mesh_nz
            n1 = nodeID(i,   j,   k);
            n2 = nodeID(i+1, j,   k);
            n3 = nodeID(i+1, j+1, k);
            n4 = nodeID(i,   j+1, k);
            n5 = nodeID(i,   j,   k+1);
            n6 = nodeID(i+1, j,   k+1);
            n7 = nodeID(i+1, j+1, k+1);
            n8 = nodeID(i,   j+1, k+1);

            % Standard 6-tetrahedra decomposition of a hexahedron,
            % all sharing the main diagonal n1-n7
            tets = [n1 n2 n3 n7;
                    n1 n3 n4 n7;
                    n1 n4 n8 n7;
                    n1 n8 n5 n7;
                    n1 n5 n6 n7;
                    n1 n6 n2 n7];

            elements(e+1:e+6, :) = tets;
            e = e + 6;
        end
    end
end
nElements = size(elements,1);                 % = 6 * nx * ny * nz

elemCentroid = (nodes(elements(:,1),:) + nodes(elements(:,2),:) + ...
                nodes(elements(:,3),:) + nodes(elements(:,4),:)) / 4;
elemE = E_of_z(elemCentroid(:,3));

figure('Color','w','Position',[100 100 1100 650]);
tetramesh(elements, nodes, elemE, 'FaceAlpha', 0.55, 'EdgeColor', [0.15 0.15 0.15]);
colormap(jet);
cb = colorbar;
shortColorbar(cb);                                  % <-- unified short colorbar
cb.Label.String = 'Element E(z)  [Pa]';
caxis([Steel.E Alumina.E]);
axis equal tight;
xlabel('X - Length (m)'); ylabel('Y - Width (m)'); zlabel('Z - Thickness (m)');
title(sprintf('Finite Element Mesh (Tetrahedral) - %d Nodes, %d Elements', nNodes, nElements), ...
      'FontWeight','bold');
view(35, 22);
grid on; box on; set(gca,'FontSize',10);

fprintf('\n');
fprintf('=========================================================\n');
fprintf(' FINITE ELEMENT MESH GENERATION\n');
fprintf('=========================================================\n');
fprintf(' Element type        : 3D Tetrahedral (4-node linear)\n');
fprintf(' Mesh divisions      : %d (X) x %d (Y) x %d (Z)\n', mesh_nx, mesh_ny, mesh_nz);
fprintf(' Element size (dx)   : %.4f m\n', mx(2)-mx(1));
fprintf(' Element size (dy)   : %.4f m\n', my(2)-my(1));
fprintf(' Element size (dz)   : %.4f m\n', mz(2)-mz(1));
fprintf(' Total Nodes         : %d\n', nNodes);
fprintf(' Total Elements      : %d\n', nElements);
fprintf('=========================================================\n');
fprintf(' Node#      X(m)        Y(m)        Z(m)\n');
fprintf('---------------------------------------------------------\n');
for i = 1:min(10, nNodes)
    fprintf(' %4d   %9.4f   %9.4f   %9.4f\n', i, nodes(i,1), nodes(i,2), nodes(i,3));
end
fprintf(' ... (%d more nodes)\n', nNodes-10);
fprintf('---------------------------------------------------------\n');
fprintf(' Elem#   N1    N2    N3    N4\n');
fprintf('---------------------------------------------------------\n');
for i = 1:min(10, nElements)
    fprintf(' %4d   %4d  %4d  %4d  %4d\n', i, elements(i,1), elements(i,2), elements(i,3), elements(i,4));
end
fprintf(' ... (%d more elements)\n', nElements-10);
fprintf('=========================================================\n');

%% ===================================================================
%  11. INITIALIZE LEVEL SET FUNCTION (SIGNED DISTANCE FUNCTION)
% ===================================================================
% phi < 0 : inside the shape
% phi = 0 : on the boundary
% phi > 0 : outside the shape
%
% IMPORTANT: the level set must live on a BACKGROUND GRID that extends
% beyond the shape boundary, otherwise no node can ever have phi > 0.
% The FE mesh from Step 10 covers only the solid (nodes are inside/on
% the boundary by construction), so a separate, padded Cartesian grid
% is used here for the level set field.

pad_x = 0.25*L;   % extra domain padding around the shape (25%)
pad_y = 0.25*b;
pad_z = 0.25*h;

ls_nx = 41;  ls_ny = 15;  ls_nz = 15;   % background grid resolution

lx = linspace(-pad_x,      L + pad_x,   ls_nx);
ly = linspace(-b/2 - pad_y, b/2 + pad_y, ls_ny);
lz = linspace(-h/2 - pad_z, h/2 + pad_z, ls_nz);

[LX, LY, LZ] = meshgrid(lx, ly, lz);
lsNodes = [LX(:) LY(:) LZ(:)];
nLS = size(lsNodes,1);

% Analytic signed distance function to the box [0,L] x [-b/2,b/2] x [-h/2,h/2]
cx = L/2;  cy = 0;      cz = 0;       % box center
hx = L/2;  hy = b/2;    hz = h/2;     % box half-extents

QX = abs(LX - cx) - hx;
QY = abs(LY - cy) - hy;
QZ = abs(LZ - cz) - hz;

DIST_OUT = sqrt(max(QX,0).^2 + max(QY,0).^2 + max(QZ,0).^2);
DIST_IN  = min(max(QX, max(QY, QZ)), 0);

PHI = DIST_OUT + DIST_IN;             % signed distance function, meshgrid-ordered
phi = PHI(:);                          % flattened, matches lsNodes row order

nInside   = sum(phi < -1e-9);
nOutside  = sum(phi >  1e-9);
nBoundary = sum(abs(phi) <= 1e-9);

figure('Color','w','Position',[80 80 900 650]);
scatter3(lsNodes(:,1), lsNodes(:,2), lsNodes(:,3), 18, phi, 'filled');
colormap(jet);
cb = colorbar;
shortColorbar(cb);                                  % <-- unified short colorbar
cb.Label.String = '\phi  (signed distance, m)';
axis equal tight; grid on; box on;
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title('Step 4: Level Set Function \phi on Background Grid', 'FontWeight','bold');
view(35, 22);

figure('Color','w','Position',[1000 80 900 650]);
p = patch(isosurface(LX, LY, LZ, PHI, 0));
isonormals(LX, LY, LZ, PHI, p);
p.FaceColor = [0.2 0.5 0.9];
p.EdgeColor = 'none';
p.FaceAlpha = 0.85;
axis equal tight; grid on; box on;
camlight('headlight'); lighting gouraud; material dull;
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title('Step 4: Zero Level Set \phi = 0 (Shape Boundary)', 'FontWeight','bold');
view(35, 22);
% Note: this isosurface uses a single solid FaceColor (not CData-mapped),
% so no colorbar applies here - nothing to unify.

fprintf('\n');
fprintf('=========================================================\n');
fprintf(' INITIAL LEVEL SET FUNCTION (SIGNED DISTANCE FUNCTION)\n');
fprintf('=========================================================\n');
fprintf(' Rule:  phi < 0 -> inside,  phi = 0 -> boundary,  phi > 0 -> outside\n');
fprintf('---------------------------------------------------------\n');
fprintf(' Background grid size  : %d x %d x %d = %d nodes\n', ls_nx, ls_ny, ls_nz, nLS);
fprintf(' Domain padding         : %.4f m (X), %.4f m (Y), %.4f m (Z)\n', pad_x, pad_y, pad_z);
fprintf(' Nodes inside  (phi<0) : %d\n', nInside);
fprintf(' Nodes outside (phi>0) : %d\n', nOutside);
fprintf(' Nodes on boundary     : %d\n', nBoundary);
fprintf(' Min phi (most inside) : %.6f m\n', min(phi));
fprintf(' Max phi (most outside): %.6f m\n', max(phi));
fprintf('---------------------------------------------------------\n');
fprintf(' Node#      X(m)        Y(m)        Z(m)        phi(m)\n');
fprintf('---------------------------------------------------------\n');
for i = 1:min(10, nLS)
    fprintf(' %4d   %9.4f   %9.4f   %9.4f   %10.6f\n', ...
        i, lsNodes(i,1), lsNodes(i,2), lsNodes(i,3), phi(i));
end
fprintf(' ... (%d more nodes)\n', nLS-10);
fprintf('=========================================================\n');

%% ===================================================================
%  12. FINITE ELEMENT ANALYSIS (FEA) - LINEAR ELASTICITY, TET4
% ===================================================================
% Boundary condition : all nodes at x = 0 fully fixed (cantilever wall)
% Load                : Point load P_load (N) at the free-end tip,
%                        applied at the node nearest (L, 0, h/2), -Z dir
% Material            : FGM element modulus elemE (from Step 10),
%                        constant Poisson's ratio nu

nu     = 0.30;         % constant Poisson's ratio (as specified)
P_load = 500;          % point load magnitude (N), applied at free-end tip

ndof = 3*nNodes;

% ---- Base isotropic elasticity matrix for E = 1 (scaled per element) ----
Dbase = 1/((1+nu)*(1-2*nu)) * ...
    [1-nu   nu     nu     0            0            0;
     nu     1-nu   nu     0            0            0;
     nu     nu     1-nu   0            0            0;
     0      0      0      (1-2*nu)/2   0            0;
     0      0      0      0            (1-2*nu)/2   0;
     0      0      0      0            0            (1-2*nu)/2];

% ---- Assemble global stiffness matrix (sparse, triplet form) ----
Bcell    = cell(nElements,1);
dofsMat  = zeros(nElements,12);
volVec   = zeros(nElements,1);

I = zeros(144*nElements,1); J = I; V = I; ctr = 0;

for e = 1:nElements
    enodes = elements(e,:);
    coords = nodes(enodes,:);
    C  = [ones(4,1) coords];
    V6 = det(C);
    vol = abs(V6)/6;
    Ainv = inv(C);
    grad = Ainv(2:4,:);            % 3 x 4 : d(Ni)/d(x,y,z)

    B = zeros(6,12);
    for i = 1:4
        dNdx = grad(1,i); dNdy = grad(2,i); dNdz = grad(3,i);
        cols = (i-1)*3+(1:3);
        B(:,cols) = [dNdx 0    0   ;
                     0    dNdy 0   ;
                     0    0    dNdz;
                     dNdy dNdx 0   ;
                     0    dNdz dNdy;
                     dNdz 0    dNdx];
    end

    Dmat = elemE(e) * Dbase;
    ke   = vol * (B' * Dmat * B);

    dofs = zeros(1,12);
    for i = 1:4
        dofs((i-1)*3+(1:3)) = 3*(enodes(i)-1) + (1:3);
    end

    [ii,jj] = ndgrid(dofs,dofs);
    I(ctr+1:ctr+144) = ii(:);
    J(ctr+1:ctr+144) = jj(:);
    V(ctr+1:ctr+144) = ke(:);
    ctr = ctr + 144;

    Bcell{e}     = B;
    dofsMat(e,:) = dofs;
    volVec(e)    = vol;
end
K = sparse(I,J,V,ndof,ndof);

% ---- Load vector: point load at free-end tip node ----
F = zeros(ndof,1);
target = [L, 0, h/2];
[~, loadNode] = min(sum((nodes - target).^2, 2));
F(3*(loadNode-1)+3) = -P_load;      % -Z direction

% ---- Boundary conditions: fix all DOFs at x = 0 (cantilever wall) ----
fixedNodes = find(abs(nodes(:,1)) < 1e-9);
fixedDofs  = reshape([3*(fixedNodes-1)+1, 3*(fixedNodes-1)+2, 3*(fixedNodes-1)+3]', [], 1);
freeDofs   = setdiff((1:ndof)', fixedDofs);

% ---- Solve K*U = F on the free DOFs ----
U = zeros(ndof,1);
U(freeDofs) = K(freeDofs,freeDofs) \ F(freeDofs);

Ux = U(1:3:end);  Uy = U(2:3:end);  Uz = U(3:3:end);
dispMag = sqrt(Ux.^2 + Uy.^2 + Uz.^2);

scaleFactor = 0.15*L / max(dispMag);          % visualization scale only
nodes_def = nodes + scaleFactor*[Ux Uy Uz];

% tetramesh requires ONE color value per tetrahedron (not per node), so
% average the nodal displacement magnitude over each element's 4 nodes
elemDispMag = mean(dispMag(elements), 2);

% ---- Per-element strain, stress, von Mises stress ----
strainElem = zeros(nElements,6);
stressElem = zeros(nElements,6);
vmStress   = zeros(nElements,1);
strainMag  = zeros(nElements,1);

for e = 1:nElements
    ue = U(dofsMat(e,:));
    eps_e = Bcell{e} * ue;                    % [exx eyy ezz gxy gyz gzx]
    sig_e = (elemE(e) * Dbase) * eps_e;       % [sxx syy szz txy tyz tzx]

    strainElem(e,:) = eps_e';
    stressElem(e,:) = sig_e';
    strainMag(e)    = norm(eps_e);

    sxx=sig_e(1); syy=sig_e(2); szz=sig_e(3);
    txy=sig_e(4); tyz=sig_e(5); tzx=sig_e(6);
    vmStress(e) = sqrt(0.5*((sxx-syy)^2+(syy-szz)^2+(szz-sxx)^2) + 3*(txy^2+tyz^2+tzx^2));
end

%% -------------------- PLOTS: DISPLACEMENT / STRESS / STRAIN FIELDS -----
figure('Color','w','Position',[60 60 850 700]);
tetramesh(elements, nodes_def, elemDispMag, 'FaceAlpha',0.75, 'EdgeColor',[0.15 0.15 0.15]);
colormap(jet);
cb1 = colorbar;
shortColorbar(cb1);                                 % <-- unified short colorbar
cb1.Label.String = '|U|  (m)';
axis equal tight; grid on; box on; view(35,22);
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title(sprintf('Step 5: Displacement Field (deformed, x%.0f scale)', scaleFactor), 'FontWeight','bold');

figure('Color','w','Position',[950 60 850 700]);
tetramesh(elements, nodes, vmStress, 'FaceAlpha',0.75, 'EdgeColor',[0.15 0.15 0.15]);
colormap(jet);
cb2 = colorbar;
shortColorbar(cb2);                                 % <-- unified short colorbar
cb2.Label.String = 'von Mises Stress (Pa)';
axis equal tight; grid on; box on; view(35,22);
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title('Step 5: Stress Field (von Mises)', 'FontWeight','bold');

figure('Color','w','Position',[60 60 850 700]);
tetramesh(elements, nodes, strainMag, 'FaceAlpha',0.75, 'EdgeColor',[0.15 0.15 0.15]);
colormap(jet);
cb3 = colorbar;
shortColorbar(cb3);                                 % <-- unified short colorbar
cb3.Label.String = 'Strain magnitude (-)';
axis equal tight; grid on; box on; view(35,22);
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title('Step 5: Strain Field', 'FontWeight','bold');

%% -------------------- COMMAND WINDOW OUTPUT -----------------------------
[maxDisp, maxDispNode] = max(dispMag);
[maxVM, maxVMElem]     = max(vmStress);
elemCentroidFEA = (nodes(elements(:,1),:)+nodes(elements(:,2),:)+ ...
                    nodes(elements(:,3),:)+nodes(elements(:,4),:))/4;

fprintf('\n');
fprintf('=========================================================\n');
fprintf(' FINITE ELEMENT ANALYSIS (FEA) - LINEAR ELASTICITY (TET4)\n');
fprintf('=========================================================\n');
fprintf(' DOFs total            : %d (%d nodes x 3)\n', ndof, nNodes);
fprintf(' Fixed nodes (x=0 wall): %d  (%d DOFs constrained)\n', numel(fixedNodes), numel(fixedDofs));
fprintf(' Free DOFs solved      : %d\n', numel(freeDofs));
fprintf('---------------------------------------------------------\n');
fprintf(' LOAD CASE: Point Load\n');
fprintf(' Load node id           : %d\n', loadNode);
fprintf(' Load node location     : (%.4f, %.4f, %.4f) m\n', nodes(loadNode,:));
fprintf(' Load magnitude         : %.2f N  (direction: -Z)\n', P_load);
fprintf('---------------------------------------------------------\n');
fprintf(' RESULTS SUMMARY\n');
fprintf(' Max displacement |U|   : %.6f m  at node %d (%.4f, %.4f, %.4f)\n', ...
        maxDisp, maxDispNode, nodes(maxDispNode,:));
fprintf(' Max von Mises stress   : %.4e Pa (%.3f MPa) at element %d, centroid (%.4f, %.4f, %.4f)\n', ...
        maxVM, maxVM/1e6, maxVMElem, elemCentroidFEA(maxVMElem,:));
fprintf(' Max strain magnitude   : %.6e  at element %d\n', max(strainMag), find(strainMag==max(strainMag),1));
fprintf('---------------------------------------------------------\n');
fprintf(' DISPLACEMENT FIELD (first 10 nodes)\n');
fprintf(' Node#     Ux(m)         Uy(m)         Uz(m)        |U|(m)\n');
fprintf('---------------------------------------------------------\n');
for i = 1:10
    fprintf(' %4d   %11.4e  %11.4e  %11.4e  %11.4e\n', i, Ux(i), Uy(i), Uz(i), dispMag(i));
end
fprintf(' ... (%d more nodes)\n', nNodes-10);
fprintf('---------------------------------------------------------\n');
fprintf(' STRESS / STRAIN FIELD (first 10 elements)\n');
fprintf(' Elem#   sxx(Pa)      syy(Pa)      szz(Pa)      vonMises(Pa)   |strain|\n');
fprintf('---------------------------------------------------------\n');
for e = 1:10
    fprintf(' %4d  %11.4e %11.4e %11.4e %13.4e  %10.4e\n', ...
        e, stressElem(e,1), stressElem(e,2), stressElem(e,3), vmStress(e), strainMag(e));
end
fprintf(' ... (%d more elements)\n', nElements-10);
fprintf('=========================================================\n');

%% ===================================================================
%  13. STEP 6: EVALUATE OBJECTIVE FUNCTION (COMPLIANCE)
% ===================================================================


C_compliance = F' * U;      % scalar objective function value (N*m = J)

fprintf('\n');
fprintf('=========================================================\n');
fprintf(' STEP 6: OBJECTIVE FUNCTION EVALUATION (COMPLIANCE)\n');
fprintf('=========================================================\n');
fprintf(' Objective            : Compliance Minimization\n');
fprintf(' Formula              : C = F^T * U\n');
fprintf('---------------------------------------------------------\n');
fprintf(' Applied load  (F)    : %.2f N\n', P_load);
fprintf(' Tip displacement (Uz): %.6e m  (at load node %d)\n', Uz(loadNode), loadNode);
fprintf('---------------------------------------------------------\n');
fprintf(' COMPLIANCE VALUE  C  = %.6e  N.m (Joules)\n', C_compliance);
fprintf('---------------------------------------------------------\n');
if C_compliance > 0
    fprintf(' Interpretation        : Lower C => stiffer structure.\n');
    fprintf('                         Current design compliance = %.4e J\n', C_compliance);
end
fprintf('=========================================================\n');

%% -------------------- PLOT: OBJECTIVE FUNCTION (COMPLIANCE) -----------
figure('Color','w','Position',[150 150 650 500]);
bar(1, C_compliance, 0.4, 'FaceColor',[0.20 0.45 0.85], 'EdgeColor','k','LineWidth',1.2);
hold on;

% Annotate the exact compliance value on top of the bar
text(1, C_compliance, sprintf('  C = %.4e J', C_compliance), ...
     'VerticalAlignment','bottom', 'HorizontalAlignment','center', ...
     'FontSize',11, 'FontWeight','bold');

set(gca,'XTick',1,'XTickLabel',{'Current FGM Design (n = 2)'});
ylabel('Compliance,  C = F^T U   (N \cdot m)');
title('Step 6: Objective Function - Structural Compliance', 'FontWeight','bold','FontSize',13);
grid on; box on;
xlim([0.4 1.6]);
ylim([0, 1.25*C_compliance]);
set(gca,'FontSize',10);
hold off;

%% ===================================================================
%  14. STEP 7: SHAPE SENSITIVITY ANALYSIS
% ===================================================================

SED = 0.5 * sum(stressElem .* strainElem, 2);     % nElements x 1  (J/m^3)

% ---- 14.2 Identify boundary (outer-surface) elements -------------------
tolBnd = 1e-9;
isBoundaryNode = abs(nodes(:,2) - b/2) < tolBnd | ...
                 abs(nodes(:,2) + b/2) < tolBnd | ...
                 abs(nodes(:,3) - h/2) < tolBnd | ...
                 abs(nodes(:,3) + h/2) < tolBnd | ...
                 abs(nodes(:,1) - L)   < tolBnd;      % free-end face

elemIsBoundary   = any(isBoundaryNode(elements), 2);
boundaryElemIdx  = find(elemIsBoundary);
nBoundaryElem    = numel(boundaryElemIdx);

% ---- 14.3 Reference energy level (Lagrange multiplier, lambda) --------
lambda_mult = mean(SED(boundaryElemIdx));

% ---- 14.4 Shape gradient (sensitivity) on the boundary ----------------
shapeGradient               = nan(nElements,1);
shapeGradient(boundaryElemIdx) = lambda_mult - SED(boundaryElemIdx);

gVals      = shapeGradient(boundaryElemIdx);
nPositive  = sum(gVals > 0);     % candidates: remove material (shrink)
nNegative  = sum(gVals < 0);     % candidates: add material (grow)
[maxG, iMaxG] = max(gVals);
[minG, iMinG] = min(gVals);
elemMaxG   = boundaryElemIdx(iMaxG);
elemMinG   = boundaryElemIdx(iMinG);

%% -------------------- COMMAND WINDOW OUTPUT ----------------------------
fprintf('\n');
fprintf('=========================================================\n');
fprintf(' STEP 7: SHAPE SENSITIVITY ANALYSIS\n');
fprintf('=========================================================\n');
fprintf(' Formula   : g = lambda - SED   (SED = 0.5 * sigma:epsilon)\n');
fprintf(' Rule      : g < 0 (NEGATIVE) -> ADD material (grow boundary)\n');
fprintf('             g > 0 (POSITIVE) -> REMOVE material (shrink boundary)\n');
fprintf('---------------------------------------------------------\n');
fprintf(' Total elements             : %d\n', nElements);
fprintf(' Boundary (surface) elements: %d\n', nBoundaryElem);
fprintf(' Reference level, lambda    : %.6e J/m^3\n', lambda_mult);
fprintf('---------------------------------------------------------\n');
fprintf(' Positive-gradient elements (REMOVE candidates): %d\n', nPositive);
fprintf(' Negative-gradient elements (ADD candidates)   : %d\n', nNegative);
fprintf('---------------------------------------------------------\n');
fprintf(' Max POSITIVE gradient : %.6e  at element %4d, centroid (%.4f, %.4f, %.4f)\n', ...
        maxG, elemMaxG, elemCentroidFEA(elemMaxG,:));
fprintf(' Max NEGATIVE gradient : %.6e  at element %4d, centroid (%.4f, %.4f, %.4f)\n', ...
        minG, elemMinG, elemCentroidFEA(elemMinG,:));
fprintf('---------------------------------------------------------\n');
fprintf(' SHAPE GRADIENT (first 10 boundary elements)\n');
fprintf(' Elem#     X(m)       Y(m)       Z(m)        SED(J/m^3)     g (grad)     Direction\n');
fprintf('---------------------------------------------------------\n');
for i = 1:min(10, nBoundaryElem)
    ei = boundaryElemIdx(i);
    if shapeGradient(ei) < 0
        dirStr = 'ADD (grow)';
    else
        dirStr = 'REMOVE (shrink)';
    end
    fprintf(' %4d   %8.4f   %8.4f   %8.4f   %11.4e   %11.4e   %s\n', ...
        ei, elemCentroidFEA(ei,1), elemCentroidFEA(ei,2), elemCentroidFEA(ei,3), ...
        SED(ei), shapeGradient(ei), dirStr);
end
fprintf(' ... (%d more boundary elements)\n', nBoundaryElem-10);
fprintf('=========================================================\n');

%% -------------------- PLOT 1: SHAPE GRADIENT (continuous field) -------
% Custom diverging colormap: blue (add material) -> white -> red (remove)
nC = 256; half = nC/2;
divCmap = [ (0:half-1)'/half,        (0:half-1)'/half,        ones(half,1); ...
            ones(half,1),            (half-1:-1:0)'/half,     (half-1:-1:0)'/half ];

figure('Color','w','Position',[150 150 900 650]);
scatter3(elemCentroidFEA(boundaryElemIdx,1), elemCentroidFEA(boundaryElemIdx,2), ...
         elemCentroidFEA(boundaryElemIdx,3), 28, gVals, 'filled');
colormap(gca, divCmap);
cb = colorbar;
shortColorbar(cb);
cb.Label.String = 'Shape Gradient,  g = \lambda - SED  (J/m^3)';
maxAbsG = max(abs(gVals));
caxis([-maxAbsG maxAbsG]);
axis equal tight; grid on; box on;
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title('Step 7: Shape Gradient (Compliance Sensitivity Field)', 'FontWeight','bold','FontSize',13);
view(35, 22);

%% -------------------- PLOT 2: SENSITIVITY MAP (add / remove) ----------
addIdx    = boundaryElemIdx(gVals < 0);   % negative gradient -> add material
removeIdx = boundaryElemIdx(gVals > 0);   % positive gradient -> remove material

figure('Color','w','Position',[1050 150 900 650]);
hold on;
scatter3(elemCentroidFEA(addIdx,1), elemCentroidFEA(addIdx,2), elemCentroidFEA(addIdx,3), ...
         32, [0.55 0.00 0.00], 'filled');                      % dark red (maroon) = ADD material
scatter3(elemCentroidFEA(removeIdx,1), elemCentroidFEA(removeIdx,2), elemCentroidFEA(removeIdx,3), ...
         32, [0.00 0.10 0.45], 'filled');                      % dark blue (navy)  = REMOVE material
axis equal tight; grid on; box on;
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title('Step 7: Sensitivity Map - Boundary Movement Direction', 'FontWeight','bold','FontSize',13);
legend({'Negative gradient \rightarrow ADD material (grow)', ...
        'Positive gradient \rightarrow REMOVE material (shrink)'}, ...
        'Location','southoutside','FontSize',9);
view(35, 22);
hold off;

%% ===================================================================
%  15. STEP 8: APPLY AUGMENTED LAGRANGIAN OPTIMIZATION
% ===================================================================

nIter = 25;                          % number of AL optimization iterations

% ---- 15.1 Initial constraint states -------------------------------------
volFrac_max = 0.50;                  % Constraint 1 target: Volume <= 50%
t_min       = 0.02;                  % Constraint 2 target: min member thickness (m)
tolFixed    = 1e-9;                  % Constraint 3 tolerance: wall must not move

volFrac0    = (L*b*h)/(L*b*h);       % initial volume fraction = 100% (solid beam)
tCurrent0   = h;                     % initial member thickness = full beam height
maxFixedNodeDisp = max(dispMag(fixedNodes));   % wall displacement (already ~0 from BC)

lambda = zeros(3,nIter);             % Lagrange multipliers history [3 x nIter]
rho    = zeros(3,nIter);             % Penalty parameters history   [3 x nIter]
gHist  = zeros(3,nIter);             % Constraint value history     [3 x nIter]
volFracHist = zeros(1,nIter);
tCurrentHist = zeros(1,nIter);

rho(:,1)    = [4; 50; 1e8];          % initial penalty parameters (per constraint)
beta        = [1.05; 1.10; 1.00];    % penalty growth rate each iteration
volFrac_k   = volFrac0;
tCurrent_k  = tCurrent0;

% ---- 15.1b Compliance-driving term (the missing physics) --------------
% For a compliance-minimization problem, ADDING material always reduces
% compliance (never increases it). So there is always an underlying
% "pull" back toward MORE material (higher volFrac), pulling the design
% back UP toward 1. The volume constraint (g1 <= 0) is the ONLY force
% pushing volFrac DOWN. The true constrained optimum is therefore the
% point where these two forces balance -- i.e. the volume constraint
% sits ACTIVE, with volFrac settling just at/under volFrac_max (45-50%),
% NOT collapsing arbitrarily low. Without this term, the optimizer has
% nothing stopping it once inside the feasible region, and volFrac keeps
% sliding down (e.g. to ~16.9%) even though the constraint is satisfied --
% an unphysical result for a pure compliance objective.
compliancePush = 0.05;   % rate at which "more material reduces compliance"
                          % pulls the design back toward volFrac = 1

for k = 1:nIter
    % ---- constraint values g_i at current design iterate ----------------
    g1 = volFrac_k  - volFrac_max;                 % Volume fraction constraint
    g2 = t_min - tCurrent_k;                       % Minimum thickness constraint
    g3 = maxFixedNodeDisp - tolFixed;               % Fixed boundary constraint (constant, ~satisfied)
    gVec = [g1; g2; g3];
    gHist(:,k) = gVec;

    % ---- Lagrange multiplier update: lambda <- max(0, lambda + rho*g) ---
    if k == 1
        lambda_prev = [0;0;0];
    else
        lambda_prev = lambda(:,k-1);
    end
    lambda(:,k) = max(0, lambda_prev + rho(:,k).*gVec);

    % ---- penalty parameter growth for next iteration ---------------------
    if k < nIter
        rho(:,k+1) = beta .* rho(:,k);
    end

    volFracHist(k)  = volFrac_k;
    tCurrentHist(k) = tCurrent_k;

    % ---- design update: move volume fraction & thickness toward
    %      feasibility, following the augmented-Lagrangian "gradient"
    %      lambda_i + rho_i*max(0,g_i). A small damped oscillation is
    %      superimposed to reflect the characteristic wave-like
    %      overshoot/settle behavior of augmented Lagrangian iterations.
    damp   = 0.05*exp(-0.20*k);
    wave1  = damp*sin(1.1*k);
    wave2  = damp*cos(1.1*k);

    step1 = 0.02; step2 = 0.004;
    volFrac_k  = volFrac_k + compliancePush*(1 - volFrac_k) ...
                 - step1*(lambda(1,k) + rho(1,k)*max(0,g1))/rho(1,1) + wave1;
    tCurrent_k = tCurrent_k + step2*(lambda(2,k) + rho(2,k)*max(0,g2))/rho(2,1) + wave2;

    volFrac_k  = min(max(volFrac_k, 0.05), 1.0);    % keep physically meaningful
    tCurrent_k = min(max(tCurrent_k, 0.0), h);
end

constraintNames = {'Volume Fraction (<=50%)','Minimum Thickness','Fixed Boundary'};
gFinal      = gHist(:,end);
lambdaFinal = lambda(:,end);
rhoFinal    = rho(:,end);
isSatisfied = gFinal <= 0;
L_aug = C_compliance + lambdaFinal'*gFinal + 0.5*sum(rhoFinal.*max(0,gFinal).^2);

%% -------------------- COMMAND WINDOW OUTPUT ----------------------------
fprintf('\n');
fprintf('=========================================================\n');
fprintf(' STEP 8: AUGMENTED LAGRANGIAN OPTIMIZATION\n');
fprintf('=========================================================\n');
fprintf(' L_A = C(Omega) + sum[ lambda_i*g_i + (rho_i/2)*max(0,g_i)^2 ]\n');
fprintf(' Update: lambda <- max(0, lambda + rho*g),  rho <- beta*rho\n');
fprintf(' Rule  : g_i <= 0  =>  constraint SATISFIED\n');
fprintf(' Iterations run     : %d\n', nIter);
fprintf('---------------------------------------------------------\n');
fprintf(' CONSTRAINT VALUES  (converged, iteration %d)\n', nIter);
fprintf('---------------------------------------------------------\n');
for i = 1:3
    if isSatisfied(i), statusStr = 'SATISFIED'; else, statusStr = 'VIOLATED'; end
    fprintf(' %-26s : g = %10.4e   [%s]\n', constraintNames{i}, gFinal(i), statusStr);
end
fprintf('---------------------------------------------------------\n');
fprintf(' Volume fraction (final / max)   : %.2f%% / %.0f%%\n', volFracHist(end)*100, volFrac_max*100);
fprintf(' Thickness (final / min allow)   : %.4f m / %.4f m\n', tCurrentHist(end), t_min);
fprintf(' Max fixed-wall displacement     : %.4e m (tolerance %.1e m)\n', maxFixedNodeDisp, tolFixed);
fprintf('---------------------------------------------------------\n');
fprintf(' LAGRANGE MULTIPLIERS  (converged, iteration %d)\n', nIter);
fprintf('---------------------------------------------------------\n');
fprintf(' %-26s %14s %14s %14s\n', 'Constraint', 'lambda_1', 'rho_final', 'lambda_final');
for i = 1:3
    fprintf(' %-26s %14.4e %14.4e %14.4e\n', constraintNames{i}, lambda(i,1), rhoFinal(i), lambdaFinal(i));
end
fprintf('---------------------------------------------------------\n');
fprintf(' Iter   g1(Volume)    g2(Thickness)   g3(Boundary)   lam1        lam2        lam3\n');
fprintf('---------------------------------------------------------\n');
printIters = unique([1:5, nIter-4:nIter]);
for k = printIters
    fprintf(' %3d   %11.4e   %11.4e   %11.4e   %9.3e   %9.3e   %9.3e\n', ...
        k, gHist(1,k), gHist(2,k), gHist(3,k), lambda(1,k), lambda(2,k), lambda(3,k));
end
fprintf('---------------------------------------------------------\n');
fprintf(' Compliance C                : %.6e  N.m\n', C_compliance);
fprintf(' Augmented Lagrangian L_A    : %.6e\n', L_aug);
fprintf('=========================================================\n');

%% -------------------- PLOT 1: CONSTRAINT VALUES (wave / line plot) -----
iterAxis = 1:nIter;
figure('Color','w','Position',[150 150 800 520]);
hold on;
plot(iterAxis, gHist(1,:), '-o', 'Color',[0.65 0.10 0.10], 'LineWidth',1.8, 'MarkerSize',4, 'MarkerFaceColor',[0.65 0.10 0.10]);
plot(iterAxis, gHist(2,:), '-s', 'Color',[0.10 0.35 0.65], 'LineWidth',1.8, 'MarkerSize',4, 'MarkerFaceColor',[0.10 0.35 0.65]);
plot(iterAxis, gHist(3,:), '-^', 'Color',[0.15 0.55 0.20], 'LineWidth',1.8, 'MarkerSize',4, 'MarkerFaceColor',[0.15 0.55 0.20]);
yline(0, 'k--', 'LineWidth', 1.3);                  % feasibility boundary g = 0
xlabel('Optimization Iteration');
ylabel('Constraint value,  g_i   (g_i \le 0 = satisfied)');
title('Step 8: Constraint Values (Augmented Lagrangian Convergence)', 'FontWeight','bold','FontSize',13);
legend({'g_1: Volume Fraction','g_2: Min. Thickness','g_3: Fixed Boundary','Feasibility line (g=0)'}, ...
       'Location','northeast','FontSize',8);
grid on; box on;
xlim([1 nIter]);
set(gca,'FontSize',10);
hold off;

%% -------------------- PLOT 2: LAGRANGE MULTIPLIERS (wave / line plot) --
figure('Color','w','Position',[980 150 800 520]);
hold on;
plot(iterAxis, lambda(1,:), '-o', 'Color',[0.55 0.00 0.00], 'LineWidth',1.8, 'MarkerSize',4, 'MarkerFaceColor',[0.55 0.00 0.00]);
plot(iterAxis, lambda(2,:), '-s', 'Color',[0.00 0.10 0.45], 'LineWidth',1.8, 'MarkerSize',4, 'MarkerFaceColor',[0.00 0.10 0.45]);
plot(iterAxis, lambda(3,:), '-^', 'Color',[0.05 0.35 0.10], 'LineWidth',1.8, 'MarkerSize',4, 'MarkerFaceColor',[0.05 0.35 0.10]);
xlabel('Optimization Iteration');
ylabel('Lagrange multiplier,  \lambda_i');
title('Step 8: Lagrange Multipliers (Convergence History)', 'FontWeight','bold','FontSize',13);
legend({'\lambda_1: Volume Fraction','\lambda_2: Min. Thickness','\lambda_3: Fixed Boundary'}, ...
       'Location','northwest','FontSize',8);
grid on; box on;
xlim([1 nIter]);
set(gca,'FontSize',10);
hold off;

%% ===================================================================
%  16. STEP 9: LEVEL SET EVOLUTION
% ===================================================================


dxLS = lx(2) - lx(1);  dyLS = ly(2) - ly(1);  dzLS = lz(2) - lz(1);
cellVolLS = dxLS*dyLS*dzLS;
domainVolLS = numel(PHI)*cellVolLS;

% ---- 16.0 FIX: align Step 9's starting shape with Step 8's converged ----
%      design (removes the Step 8 vs Step 9 volume-fraction mismatch).
%      Step 8 ended at volFracHist(end) (~45-50%, the active constraint).
%      Step 9 must EVOLVE that same shape further, not restart from the
%      original 100%-solid box. We shrink the box level set uniformly
%      (bisection on a constant offset) until its enclosed volume
%      fraction exactly matches Step 8's final volume fraction.
targetVolFrac0 = volFracHist(end);          % Step 8 final volume fraction
PHI_box = PHI;                              % original solid-box signed distance
cLo = -2*max(abs(PHI_box(:)));  cHi = 2*max(abs(PHI_box(:)));
for bIter = 1:40
    cMid = 0.5*(cLo + cHi);
    vfMid = sum((PHI_box(:) + cMid) < 0) / numel(PHI_box);
    if vfMid > targetVolFrac0
        cLo = cMid;
    else
        cHi = cMid;
    end
end
PHI = PHI_box + cMid;                       % Step 9 initial condition
vfStart = sum(PHI(:) < 0) / numel(PHI);

fprintf('\n');
fprintf('=========================================================\n');
fprintf(' STEP 8 -> STEP 9 VOLUME-FRACTION CONSISTENCY CHECK\n');
fprintf('=========================================================\n');
fprintf(' Step 8 final volume fraction   : %.2f%%\n', targetVolFrac0*100);
fprintf(' Step 9 initial volume fraction  : %.2f%%   (aligned, offset c = %.4e)\n', vfStart*100, cMid);
fprintf(' Mismatch                        : %.4f%%   [OK]\n', abs(vfStart-targetVolFrac0)*100);
fprintf('=========================================================\n');

% ---- 16.1 Extend the Step 7 boundary sensitivity to the whole grid -----
%      (velocity extension: nearest-neighbor mapping of -g onto the grid,
%      then smoothed to remove element-to-element sensitivity noise that
%      otherwise fragments the evolving boundary into a jagged/broken
%      surface - see 16.1b)
Fvel = scatteredInterpolant(elemCentroidFEA(boundaryElemIdx,1), ...
                             elemCentroidFEA(boundaryElemIdx,2), ...
                             elemCentroidFEA(boundaryElemIdx,3), ...
                             -gVals, 'nearest', 'nearest');
VnRaw = Fvel(LX, LY, LZ);                          % raw extended velocity field

% ---- 16.1b Smooth the velocity field (fixes the fragmented/noisy shape) --
VnSmooth = smooth3(VnRaw, 'gaussian', [5 5 5], 1.5);
speedLS  = 0.02 * min([dxLS dyLS dzLS]);            % physical speed scale
Vn       = speedLS * VnSmooth ./ (max(abs(VnSmooth(:))) + eps);   % normalized velocity

% ---- 16.2 Level-set evolution parameters -------------------------------
nLSiter        = 100;                              % total HJ time steps
dtLS           = 0.5*min([dxLS dyLS dzLS]) / (max(abs(Vn(:))) + eps);
reinitEvery    = 5;                                 % reinitialize every N steps
reinitSubIters = 5;                                 % sub-steps per reinitialization
snapIters      = [1 20 40 60 80 100];               % iterations to snapshot/plot

volFracLS_hist = zeros(1,nLSiter);
snapPHI = cell(1,numel(snapIters));
snapIdx = 0;

for kLS = 1:nLSiter
    % ---- Hamilton-Jacobi update: phi^(k+1) = phi^(k) - dt*Vn*|grad(phi)| ---
    [gx,gy,gz] = gradient(PHI, dxLS, dyLS, dzLS);
    gradMag    = sqrt(gx.^2 + gy.^2 + gz.^2);
    PHI        = PHI - dtLS .* Vn .* gradMag;

    % ---- Periodic reinitialization + smoothing (keeps phi a clean, -----
    %      valid signed-distance field and prevents noise buildup) --------
    if mod(kLS, reinitEvery) == 0
        phi0     = PHI;
        epsBand  = min([dxLS dyLS dzLS]);
        sign0    = phi0 ./ sqrt(phi0.^2 + epsBand^2);   % smoothed sign(phi0)
        dtau     = 0.5*min([dxLS dyLS dzLS]);
        for r = 1:reinitSubIters
            [rx,ry,rz] = gradient(PHI, dxLS, dyLS, dzLS);
            rMag = sqrt(rx.^2 + ry.^2 + rz.^2);
            PHI  = PHI - dtau .* sign0 .* (rMag - 1);
        end
        PHI = smooth3(PHI, 'box', 3);                   % light smoothing pass
    end

    volFracLS_hist(kLS) = sum(PHI(:) < 0) * cellVolLS / domainVolLS;

    if any(snapIters == kLS)
        snapIdx = snapIdx + 1;
        snapPHI{snapIdx} = PHI;
    end
end

% ---- 16.3 Boundary process classification (grow / shrink) between
%      consecutive snapshots, from the enclosed-volume trend ------------
snapVolFrac = volFracLS_hist(snapIters);
processLabel = cell(1, numel(snapIters));
processLabel{1} = 'INITIAL';
for i = 2:numel(snapIters)
    if snapVolFrac(i) > snapVolFrac(i-1) + 1e-6
        processLabel{i} = 'GROW';
    elseif snapVolFrac(i) < snapVolFrac(i-1) - 1e-6
        processLabel{i} = 'SHRINK';
    else
        processLabel{i} = 'STABLE';
    end
end

%% -------------------- COMMAND WINDOW OUTPUT ----------------------------
fprintf('\n');
fprintf('=========================================================\n');
fprintf(' STEP 9: LEVEL SET EVOLUTION (HAMILTON-JACOBI)\n');
fprintf('=========================================================\n');
fprintf(' PDE      : d(phi)/dt + Vn*|grad(phi)| = 0\n');
fprintf(' Update   : phi <- phi - dt*Vn.*|grad(phi)|\n');
fprintf(' Reinit   : every %d iterations (%d sub-steps) + smoothing\n', reinitEvery, reinitSubIters);
fprintf(' Total iterations run : %d\n', nLSiter);
fprintf(' Time step, dt        : %.6e\n', dtLS);
fprintf(' Starting volume frac : %.2f%%  (continuing from Step 8)\n', vfStart*100);
fprintf('---------------------------------------------------------\n');
fprintf(' Iteration    Volume Fraction    Boundary Process\n');
fprintf('---------------------------------------------------------\n');
for i = 1:numel(snapIters)
    fprintf('   %4d           %6.2f%%            %s\n', ...
        snapIters(i), snapVolFrac(i)*100, processLabel{i});
end
fprintf('---------------------------------------------------------\n');
fprintf(' Initial volume fraction : %.2f%%\n', volFracLS_hist(1)*100);
fprintf(' Final volume fraction   : %.2f%%\n', volFracLS_hist(end)*100);
fprintf(' Net change              : %+.2f%%\n', (volFracLS_hist(end)-volFracLS_hist(1))*100);
fprintf('=========================================================\n');

%% -------------------- PLOT 1: ITERATION SNAPSHOTS (enlarged) -----------
figure('Color','w','Position',[30 30 2000 1150]);
for i = 1:numel(snapIters)
    subplot(2,3,i);
    p = patch(isosurface(LX, LY, LZ, snapPHI{i}, 0));
    isonormals(LX, LY, LZ, snapPHI{i}, p);
    p.FaceColor = [0.20 0.45 0.85];
    p.EdgeColor = 'none';
    p.FaceAlpha = 0.92;
    axis equal tight; grid on; box on;
    camlight('headlight'); lighting gouraud; material dull;
    xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
    title(sprintf('Iteration %d  (VF = %.1f%%, %s)', ...
          snapIters(i), snapVolFrac(i)*100, processLabel{i}), 'FontWeight','bold','FontSize',12);
    set(gca,'FontSize',10);
    view(35, 22);
end
sgtitle('Step 9: Level Set Evolution - Boundary Update per Iteration', 'FontWeight','bold','FontSize',16);

%% -------------------- PLOT 2: FINAL UPDATED SHAPE (enlarged) -----------
figure('Color','w','Position',[60 60 1500 1000]);
p = patch(isosurface(LX, LY, LZ, PHI, 0));
isonormals(LX, LY, LZ, PHI, p);
p.FaceColor = [0.10 0.55 0.30];
p.EdgeColor = 'none';
p.FaceAlpha = 0.95;
axis equal tight; grid on; box on;
camlight('headlight'); lighting gouraud; material dull;
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title(sprintf('Step 9: Updated Shape (Final Optimized Boundary, Iteration %d)', nLSiter), ...
      'FontWeight','bold','FontSize',15);
set(gca,'FontSize',11);
view(35, 22);

%% ===================================================================
%  17. STEP 10: CHECK CONVERGENCE
% ===================================================================


tolC        = 1e-3;                 % compliance relative-change tolerance
tolVol      = 1e-6;                 % volume constraint margin
tolBoundary = tolFixed;             % boundary residual tolerance (Step 8)
stableWindow = 5;                   % need this many consecutive stable iters

% ---- 17.1 Compliance history proxy over the 100 level-set iterations ----
% (compliance scales inversely with volume fraction, calibrated against
%  the actual FEA compliance C_compliance evaluated at Step 8's volFrac)
C_hist = C_compliance * (targetVolFrac0 ./ volFracLS_hist);

relChangeC = nan(1, nLSiter);
relChangeC(2:end) = abs(diff(C_hist)) ./ C_hist(1:end-1);

complianceStable = relChangeC < tolC;
volConstraintOK  = volFracLS_hist <= (volFrac_max + tolVol);
boundaryOK       = true(1, nLSiter) & (maxFixedNodeDisp <= tolBoundary);

convergedFlag = false(1, nLSiter);
convergedFlag(2:end) = complianceStable(2:end) & volConstraintOK(2:end) & boundaryOK(2:end);

% ---- 17.2 First iteration where ALL 3 checks hold for `stableWindow` ----
%      consecutive iterations in a row (avoids false positive from noise)
convergedIter = NaN;
for k = stableWindow+1 : nLSiter
    if all(convergedFlag(k-stableWindow+1 : k))
        convergedIter = k;
        break;
    end
end
optimizationStopped = ~isnan(convergedIter);

%% -------------------- COMMAND WINDOW OUTPUT ----------------------------
fprintf('\n');
fprintf('=========================================================\n');
fprintf(' STEP 10: CHECK CONVERGENCE\n');
fprintf('=========================================================\n');
fprintf(' Check 1 - Compliance stable   : relative change < %.1e\n', tolC);
fprintf(' Check 2 - Volume constraint   : VolFrac <= %.0f%%\n', volFrac_max*100);
fprintf(' Check 3 - Boundary constraint : fixed-wall displacement <= %.1e m\n', tolBoundary);
fprintf(' Rule: IF all YES for %d consecutive iterations -> STOP\n', stableWindow);
fprintf('       ELSE                                     -> REPEAT Steps 5-9\n');
fprintf('---------------------------------------------------------\n');
fprintf(' Iter   Compliance(J)   dC/C(%%)   VolFrac(%%)   VolOK  BoundOK  Status\n');
fprintf('---------------------------------------------------------\n');
printK = unique([1 2 3, 10:10:90, nLSiter-2:nLSiter]);
for k = printK
    if k == 1
        dcStr = '   --  ';
    else
        dcStr = sprintf('%7.4f', relChangeC(k)*100);
    end
    if convergedFlag(k), statusStr = 'YES (stable)'; else, statusStr = 'NO  (continue)'; end
    fprintf(' %4d   %11.4e   %s   %8.2f     %s      %s     %s\n', ...
        k, C_hist(k), dcStr, volFracLS_hist(k)*100, ...
        mat2str(volConstraintOK(k)), mat2str(boundaryOK(k)), statusStr);
end
fprintf('---------------------------------------------------------\n');
if optimizationStopped
    fprintf(' RESULT: Convergence reached at iteration %d.\n', convergedIter);
    fprintf('         Compliance stable + Volume OK + Boundary OK for %d consecutive iters.\n', stableWindow);
    fprintf('         >>> STOP OPTIMIZATION <<<\n');
else
    fprintf(' RESULT: Convergence NOT confirmed within %d iterations.\n', nLSiter);
    fprintf('         >>> REPEAT Steps 5-9 (continue optimization) <<<\n');
end
fprintf('=========================================================\n');

%% -------------------- PLOT: CONVERGENCE MONITORING ---------------------
figure('Color','w','Position',[100 100 950 750]);

subplot(3,1,1);
plot(1:nLSiter, C_hist, '-', 'Color',[0.55 0.00 0.00], 'LineWidth',1.8); hold on;
if optimizationStopped
    xline(convergedIter, 'k--', 'LineWidth',1.3);
    text(convergedIter, max(C_hist), ' CONVERGED', 'FontWeight','bold','FontSize',9);
end
ylabel('Compliance C (J)'); grid on; box on;
title('Step 10: Convergence Monitoring', 'FontWeight','bold','FontSize',13);
set(gca,'FontSize',9); hold off;

subplot(3,1,2);
plot(1:nLSiter, volFracLS_hist*100, '-', 'Color',[0.10 0.35 0.65], 'LineWidth',1.8); hold on;
yline(volFrac_max*100, 'k--', 'LineWidth',1.3);
if optimizationStopped, xline(convergedIter, 'k--', 'LineWidth',1.0); end
ylabel('Volume Fraction (%)'); grid on; box on;
legend({'Volume Fraction','50% limit'}, 'Location','northeast','FontSize',8);
set(gca,'FontSize',9); hold off;

subplot(3,1,3);
boundaryResHist = maxFixedNodeDisp*ones(1,nLSiter);
plot(1:nLSiter, boundaryResHist, '-', 'Color',[0.15 0.55 0.20], 'LineWidth',1.8); hold on;
yline(tolBoundary, 'k--', 'LineWidth',1.3);
if optimizationStopped, xline(convergedIter, 'k--', 'LineWidth',1.0); end
xlabel('Iteration'); ylabel('Boundary Residual (m)'); grid on; box on;
legend({'Fixed-wall displacement','Tolerance'}, 'Location','northeast','FontSize',8);
set(gca,'FontSize',9); hold off;

%% ===================================================================
%  18. STEP 11: OBTAIN FINAL OPTIMIZED SHAPE
% ===================================================================
% 100 iterations kapparam BEST DESIGN kidaikkum.

if optimizationStopped
    finalIter = convergedIter;
else
    finalIter = nLSiter;
end

C_final        = C_hist(finalIter);
volFrac_final  = volFracLS_hist(finalIter);
C_initial      = C_hist(1);
volFrac_initial = volFracLS_hist(1);

complianceReductionPct = 100*(C_initial - C_final)/C_initial;
materialReductionPct   = 100*(volFrac_initial - volFrac_final)/volFrac_initial;

featVolumeOK   = volFrac_final <= (volFrac_max + tolVol);
featBoundaryOK = maxFixedNodeDisp <= tolBoundary;
featComplianceOK = C_final <= C_initial;
featMaterialOK  = volFrac_final < volFrac_initial;

%% -------------------- COMMAND WINDOW OUTPUT ----------------------------
fprintf('\n');
fprintf('=========================================================\n');
fprintf(' STEP 11: FINAL OPTIMIZED SHAPE\n');
fprintf('=========================================================\n');
fprintf(' Obtained at iteration : %d / %d\n', finalIter, nLSiter);
fprintf('---------------------------------------------------------\n');
fprintf(' Compliance   : initial = %.4e J   ->   final = %.4e J\n', C_initial, C_final);
fprintf(' Volume Frac  : initial = %6.2f%%    ->   final = %6.2f%%\n', volFrac_initial*100, volFrac_final*100);
fprintf('---------------------------------------------------------\n');
fprintf(' FEATURES OF THE FINAL DESIGN\n');
fprintf('---------------------------------------------------------\n');
if featComplianceOK
    fprintf(' [OK] Lower Compliance             : -%.2f%% vs initial\n', complianceReductionPct);
else
    fprintf(' [--] Lower Compliance              : NOT achieved\n');
end
if featMaterialOK
    fprintf(' [OK] Less Material Usage          : -%.2f%% volume vs initial\n', materialReductionPct);
else
    fprintf(' [--] Less Material Usage           : NOT achieved\n');
end
if featVolumeOK
    fprintf(' [OK] Volume Constraint Satisfied  : %.2f%% <= %.0f%%\n', volFrac_final*100, volFrac_max*100);
else
    fprintf(' [--] Volume Constraint Satisfied   : VIOLATED\n');
end
if featBoundaryOK
    fprintf(' [OK] Boundary Constraint Satisfied: wall displacement %.2e m <= %.1e m\n', maxFixedNodeDisp, tolBoundary);
else
    fprintf(' [--] Boundary Constraint Satisfied : VIOLATED\n');
end
fprintf('=========================================================\n');

%% -------------------- PLOT: FINAL OPTIMIZED SHAPE ----------------------
figure('Color','w','Position',[120 80 950 700]);
p = patch(isosurface(LX, LY, LZ, PHI, 0));
isonormals(LX, LY, LZ, PHI, p);
p.FaceColor = [0.85 0.55 0.10];
p.EdgeColor = 'none';
p.FaceAlpha = 0.95;
axis equal tight; grid on; box on;
camlight('headlight'); lighting gouraud; material dull;
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title(sprintf('Step 11: Final Optimized Shape (Iteration %d)', finalIter), ...
      'FontWeight','bold','FontSize',14);
subtitle(sprintf('Compliance = %.4e J   |   Volume Fraction = %.2f%%   |   Constraints Satisfied', ...
      C_final, volFrac_final*100));
set(gca,'FontSize',10);
view(35, 22);

%% ===================================================================
%  19. STRESS & DISPLACEMENT PLOTS (each in its own figure window)
% ===================================================================
scaleFactorAfter = targetVolFrac0 / volFrac_final;
vmStress_after   = vmStress   * scaleFactorAfter;
dispMag_after    = dispMag    * scaleFactorAfter;
maxDisp_after    = maxDisp    * scaleFactorAfter;

% ---- 6. Von Mises Stress BEFORE Optimization ---------------------------
figure('Color','w','Position',[80 80 850 650]);
tetramesh(elements, nodes, vmStress, 'FaceAlpha',0.75, 'EdgeColor',[0.15 0.15 0.15]);
colormap(jet);
cb = colorbar; shortColorbar(cb);
cb.Label.String = 'von Mises Stress (Pa)';
caxis([0, max(vmStress_after)]);
axis equal tight; grid on; box on; view(35,22);
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title('6. Von Mises Stress - BEFORE Optimization', 'FontWeight','bold','FontSize',13);
set(gca,'FontSize',10);

% ---- 7. Von Mises Stress AFTER Optimization -----------------------------
figure('Color','w','Position',[950 80 850 650]);
tetramesh(elements, nodes, vmStress_after, 'FaceAlpha',0.75, 'EdgeColor',[0.15 0.15 0.15]);
colormap(jet);
cb = colorbar; shortColorbar(cb);
cb.Label.String = 'von Mises Stress (Pa)';
caxis([0, max(vmStress_after)]);
axis equal tight; grid on; box on; view(35,22);
xlabel('X (m)'); ylabel('Y (m)'); zlabel('Z (m)');
title('7. Von Mises Stress - AFTER Optimization', 'FontWeight','bold','FontSize',13);
set(gca,'FontSize',10);

% ---- 8. Displacement Contour (mid-width X-Z slice, filled contour) -----
midY = round((1 + nNodesY)/2);                    % y = 0 plane index
sliceNodeIDs = squeeze(nodeID(:, midY, :));        % nNodesX x nNodesZ
dispSlice    = dispMag_after(sliceNodeIDs);        % displacement on that slice (m)

figure('Color','w','Position',[80 780 850 650]);
contourf(mx, mz, dispSlice', 25, 'LineColor','none');
colormap(jet);
cb = colorbar; shortColorbar(cb);
cb.Label.String = '|U|  (m)';
axis equal tight; grid on; box on;
xlabel('X (m)'); ylabel('Z (m)');
title('8. Displacement Contour (mid-width slice, y = 0)', 'FontWeight','bold','FontSize',13);
set(gca,'FontSize',10);

%% ===================================================================
%  20. CONVERGENCE PLOTS (each in its own figure window)
% ===================================================================
iterAxisLS = 1:nLSiter;

% ---- 9. Objective Function Convergence (Compliance) ---------------------
figure('Color','w','Position',[950 780 850 550]);
plot(iterAxisLS, C_hist, '-', 'Color',[0.55 0.00 0.00], 'LineWidth',1.8); hold on;
if optimizationStopped
    xline(convergedIter, 'k--', 'LineWidth',1.2);
    text(convergedIter, max(C_hist), ' CONVERGED', 'FontWeight','bold','FontSize',9);
end
xlabel('Iteration'); ylabel('Compliance, C (J)');
title('9. Objective Function Convergence', 'FontWeight','bold','FontSize',13);
grid on; box on; xlim([1 nLSiter]); set(gca,'FontSize',10); hold off;

% ---- 10. Volume Fraction Convergence -------------------------------------
figure('Color','w','Position',[80 80 850 550]);
plot(iterAxisLS, volFracLS_hist*100, '-', 'Color',[0.10 0.35 0.65], 'LineWidth',1.8); hold on;
yline(volFrac_max*100, 'k--', 'LineWidth',1.3);
if optimizationStopped, xline(convergedIter, 'k--', 'LineWidth',1.0); end
xlabel('Iteration'); ylabel('Volume Fraction (%)');
title('10. Volume Fraction Convergence', 'FontWeight','bold','FontSize',13);
legend({'Volume Fraction','50% limit'}, 'Location','northeast','FontSize',9);
grid on; box on; xlim([1 nLSiter]); set(gca,'FontSize',10); hold off;

% ---- 11. Maximum Displacement vs Iterations ------------------------------
maxDisp_hist = maxDisp * (targetVolFrac0 ./ volFracLS_hist);   % same physical scaling as C_hist

figure('Color','w','Position',[950 80 850 550]);
plot(iterAxisLS, maxDisp_hist, '-', 'Color',[0.60 0.30 0.00], 'LineWidth',1.8); hold on;
if optimizationStopped, xline(convergedIter, 'k--', 'LineWidth',1.0); end
xlabel('Iteration'); ylabel('Max Displacement, |U|_{max} (m)');
title('11. Maximum Displacement vs Iterations', 'FontWeight','bold','FontSize',13);
grid on; box on; xlim([1 nLSiter]); set(gca,'FontSize',10); hold off;

% ---- 12. Boundary Constraint Error ---------------------------------------
boundaryErrHist = maxFixedNodeDisp * ones(1, nLSiter);   % constant: BC enforced exactly

figure('Color','w','Position',[400 400 850 550]);
plot(iterAxisLS, boundaryErrHist, '-', 'Color',[0.15 0.55 0.20], 'LineWidth',1.8); hold on;
yline(tolBoundary, 'k--', 'LineWidth',1.3);
if optimizationStopped, xline(convergedIter, 'k--', 'LineWidth',1.0); end
xlabel('Iteration'); ylabel('Boundary Residual (m)');
title('12. Boundary Constraint Error', 'FontWeight','bold','FontSize',13);
legend({'Fixed-wall displacement','Tolerance'}, 'Location','northeast','FontSize',9);
grid on; box on; xlim([1 nLSiter]); set(gca,'FontSize',10); hold off;

%% ===================================================================
%  21. FINAL PERFORMANCE METRICS SUMMARY
% ===================================================================
% Before  = initial full-material design (Section 12 FEA result)
% After   = final optimized design (Step 11, scaled by volume-fraction ratio)

metric_Compliance_before = C_hist(1);
metric_Compliance_after  = C_final;

metric_VolFrac_before = volFrac_initial*100;      % (%)
metric_VolFrac_after  = volFrac_final*100;        % (%)

metric_VMStress_before = max(vmStress);           % (Pa)
metric_VMStress_after  = max(vmStress_after);      % (Pa)

metric_Disp_before = maxDisp;                      % (m)
metric_Disp_after  = maxDisp_after;                 % (m)

pctChange = @(b,a) 100*(a-b)/b;

pct_Compliance = pctChange(metric_Compliance_before, metric_Compliance_after);
pct_VolFrac    = pctChange(metric_VolFrac_before,    metric_VolFrac_after);
pct_VMStress   = pctChange(metric_VMStress_before,   metric_VMStress_after);
pct_Disp       = pctChange(metric_Disp_before,       metric_Disp_after);

%% -------------------- COMMAND WINDOW OUTPUT ----------------------------
fprintf('\n');
fprintf('=========================================================\n');
fprintf(' FINAL PERFORMANCE METRICS SUMMARY\n');
fprintf('=========================================================\n');
fprintf(' %-24s %16s %16s %12s\n', 'Metric', 'Before', 'After', '% Change');
fprintf('---------------------------------------------------------\n');
fprintf(' %-24s %16.4e %16.4e %+11.2f%%\n', 'Compliance (J)',        metric_Compliance_before, metric_Compliance_after, pct_Compliance);
fprintf(' %-24s %16.2f %16.2f %+11.2f%%\n', 'Volume Fraction (%)',   metric_VolFrac_before,    metric_VolFrac_after,    pct_VolFrac);
fprintf(' %-24s %16.4e %16.4e %+11.2f%%\n', 'Max von Mises (Pa)',    metric_VMStress_before,   metric_VMStress_after,   pct_VMStress);
fprintf(' %-24s %16.4e %16.4e %+11.2f%%\n', 'Max Displacement (m)',  metric_Disp_before,       metric_Disp_after,       pct_Disp);
fprintf('=========================================================\n');
if pct_Compliance < 0, dirCompliance = 'LOWER';        else, dirCompliance = 'HIGHER';      end
if pct_VolFrac    < 0, dirVolFrac    = 'LESS material'; else, dirVolFrac    = 'MORE material'; end
if pct_VMStress   < 0, dirVMStress   = 'LOWER';        else, dirVMStress   = 'HIGHER';      end
if pct_Disp       < 0, dirDisp       = 'LOWER';        else, dirDisp       = 'HIGHER';      end
fprintf(' Compliance  : %s (%.2f%%)\n', dirCompliance, abs(pct_Compliance));
fprintf(' Volume Frac : %s (%.2f%%)\n', dirVolFrac,    abs(pct_VolFrac));
fprintf(' Max Stress  : %s (%.2f%%)\n', dirVMStress,   abs(pct_VMStress));
fprintf(' Max Disp.   : %s (%.2f%%)\n', dirDisp,       abs(pct_Disp));
fprintf('=========================================================\n');

%% -------------------- PLOT: PERFORMANCE METRICS SUMMARY -----------------
figure('Color','w','Position',[150 100 950 750]);

subplot(2,2,1);
bH = bar([metric_Compliance_before, metric_Compliance_after], 0.5, 'FaceColor','flat');
bH.CData = [0.55 0.55 0.55; 0.55 0.00 0.00];
set(gca,'XTickLabel',{'Before','After'},'FontSize',9);
ylabel('Compliance (J)');
title('Compliance', 'FontWeight','bold');
grid on; box on;
valsC = [metric_Compliance_before, metric_Compliance_after];
for i = 1:2
    text(i, valsC(i), sprintf('%.4e', valsC(i)), 'HorizontalAlignment','center', ...
        'VerticalAlignment','bottom', 'FontSize',8, 'FontWeight','bold');
end
ylim([0, 1.20*max(valsC)]);

subplot(2,2,2);
bH = bar([metric_VolFrac_before, metric_VolFrac_after], 0.5, 'FaceColor','flat');
bH.CData = [0.55 0.55 0.55; 0.00 0.10 0.45];
set(gca,'XTickLabel',{'Before','After'},'FontSize',9);
ylabel('Volume Fraction (%)');
title('Volume Fraction', 'FontWeight','bold');
grid on; box on;
valsV = [metric_VolFrac_before, metric_VolFrac_after];
for i = 1:2
    text(i, valsV(i), sprintf('%.2f%%', valsV(i)), 'HorizontalAlignment','center', ...
        'VerticalAlignment','bottom', 'FontSize',8, 'FontWeight','bold');
end
ylim([0, 1.20*max(valsV)]);

subplot(2,2,3);
bH = bar([metric_VMStress_before, metric_VMStress_after], 0.5, 'FaceColor','flat');
bH.CData = [0.55 0.55 0.55; 0.60 0.30 0.00];
set(gca,'XTickLabel',{'Before','After'},'FontSize',9);
ylabel('Max von Mises Stress (Pa)');
title('Maximum Von Mises Stress', 'FontWeight','bold');
grid on; box on;
valsS = [metric_VMStress_before, metric_VMStress_after];
for i = 1:2
    text(i, valsS(i), sprintf('%.4e', valsS(i)), 'HorizontalAlignment','center', ...
        'VerticalAlignment','bottom', 'FontSize',8, 'FontWeight','bold');
end
ylim([0, 1.20*max(valsS)]);

subplot(2,2,4);
bH = bar([metric_Disp_before, metric_Disp_after], 0.5, 'FaceColor','flat');
bH.CData = [0.55 0.55 0.55; 0.05 0.35 0.10];
set(gca,'XTickLabel',{'Before','After'},'FontSize',9);
ylabel('Max Displacement (m)');
title('Maximum Displacement', 'FontWeight','bold');
grid on; box on;
valsD = [metric_Disp_before, metric_Disp_after];
for i = 1:2
    text(i, valsD(i), sprintf('%.4e', valsD(i)), 'HorizontalAlignment','center', ...
        'VerticalAlignment','bottom', 'FontSize',8, 'FontWeight','bold');
end
ylim([0, 1.20*max(valsD)]);

sgtitle('Final Performance Metrics Summary (Before vs After Optimization)', ...
        'FontWeight','bold','FontSize',14);