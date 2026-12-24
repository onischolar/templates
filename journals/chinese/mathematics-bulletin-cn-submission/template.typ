#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let authors=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let present(v)=v!=none and v!="" and v!=[]
 let serif=(..latin-serif,..zh-serif)
 let sans=(..latin-serif.slice(0,5),..zh-sans)
 let fs(t,z,font:serif,w:"regular")=text(t,font:font,size:z,weight:w,top-edge:z,bottom-edge:0pt)
 let centerline(t,z,font:serif,w:"regular",a:0pt,b:0pt)=block(width:100%,above:a,below:b,sticky:true,{
  set par(first-line-indent:0pt,justify:false,leading:5.15pt,spacing:5.15pt)
  align(center,fs(t,z,font:font,w:w))
 })
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(x:55.3pt,y:60.95pt),header-ascent:0pt,footer:none,numbering:none,header:context{
  let i=counter(page).get().first()
  let one=i==1
  let vol=if present(f("volume")){[第#(f("volume"))卷]}else{[]}
  let issue=if present(f("issue")){[第#(f("issue"))期]}else{[]}
  let yr=if present(f("year")){[#(f("year"))年]}else{[]}
  let num=fs(str(i),9pt)
  place(bottom,dy:if one{15.35pt}else{-5.35pt},block(width:100%,stack(dir:ttb,spacing:3.5pt,
   grid(columns:(1fr,1fr,1fr),align:(left,center,right),
    if one{fs([#yr #vol #issue],9pt)}else{if calc.even(i){num}else{[]}},
    if one{fs([数学通报],9pt)}else{[]},
    if one or calc.odd(i){num}else{fs(vol,9pt)}),
   line(length:100%,stroke:.75pt))))
 })
 set text(font:serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:5.15pt,spacing:5.15pt)
 let hc=(counter("sxtb-h1"),counter("sxtb-h2"),counter("sxtb-h3"),counter("sxtb-h4"))
 show heading:head=>{
  let k=calc.min(head.level,4)-1
  hc.at(k).step()
  for one in hc.slice(k+1){one.update(0)}
  block(sticky:true,above:if head.level==1{12pt}else{6.5pt},below:3.5pt,{
   set par(first-line-indent:0pt,justify:false)
   context{
    let n=hc.slice(0,k+1).map(c=>c.get().first())
    let num=numbering("1.1",..n)
    let z=if head.level==1{12pt}else{10.5pt}
    fs([#num#h(.55em)#fs(head.body,10.5pt,font:sans,w:"bold")],z)
   }
  })
 }
 show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:end+horizon)
 set footnote(numbering:"1")
 set footnote.entry(separator:line(length:144pt,stroke:.45pt),clearance:4pt,gap:5.15pt)
 show footnote.entry:set text(font:serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5.15pt,spacing:5.15pt)
 show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
 show figure.where(kind:image):set figure(supplement:[图],gap:4pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):g=>{
  let t=if g.body.func()==table{g.body}else if g.body.func()==[].func(){g.body.children.find(x=>x.func()==table)}else{none}
  if t!=none and t.children.len()<=1+t.columns.len()*3{g}else{
   block(width:100%,breakable:true,{
    if g.caption!=none{block(sticky:true,above:0pt,below:g.gap,g.caption)}
    show block:set block(breakable:true)
    g.body
   })
  }
 }
 show figure.caption:x=>context{
  block(width:100%,sticky:x.kind==table,above:6pt,below:5pt,{
   set par(first-line-indent:0pt,justify:false,leading:5.15pt,spacing:5.15pt)
   align(center,fs([#x.supplement#h(.17em)#x.counter.display(x.numbering)#h(.7em)#x.body],9pt,font:sans,w:"bold"))
  })
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2.2pt))
 show table.cell:set text(font:serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:1.5pt),..hd.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
  }else{t}
 }
 let refs=(:)
 if present(f("ref_en")){for ln in f("ref_en").split("\n"){
  let q=ln.split("=")
  if q.len()>1 and present(q.first()){refs.insert(q.first(),q.slice(1).join("="))}
 }}
 v(43.95pt)
 centerline(meta.title,24pt,font:zh-serif,w:"bold",b:if present(f("subtitle")){33.7pt}else{8pt})
 if present(f("subtitle")){centerline(f("subtitle"),14pt,b:13.6pt)}
 if authors.len()>0{
  let exact(a)=a.affiliation_list.map(x=>x.name).filter(present).dedup()
  let units=authors.map(exact).flatten().dedup()
  let n(u)=str(units.position(x=>x==u)+1)
  let names=authors.map(a=>{
   let ks=exact(a).map(n)
   [#a.name#if units.len()>1 and ks.len()>0{super(ks.join(","))}]
  }).join("，")
  centerline(names,12pt,font:zh-kai,b:16pt)
  if units.len()>0{
   let adr=units.map(u=>{if units.len()>1{n(u)+". "};u}).join("；")
   centerline([（#adr）],9pt,b:43pt)
  }
 }
 if not meta.is_blind and present(f("funding")){
  footnote(numbering:_=>[],[基金项目：#(f("funding"))])
  counter(footnote).update(0)
 }
 if authors.len()==0{v(25pt)}
 {
  show strong:x=>fs(x.body,10.5pt,font:sans,w:"bold")
  show regex("(定理|推论|引理|猜想|注|例)[ 　]+[0-9]+"):x=>fs(x,10.5pt,font:sans,w:"bold")
  s("body")
 }
 if present(s("appendix")){block(sticky:true,above:8pt,below:5pt,fs([附录],10.5pt,font:sans,w:"bold"));s("appendix")}
 if not meta.is_blind and present(s("acknowledgements")){s("acknowledgements")}
 if slots.bibliography not in (none,[],[ ]){
  block(sticky:true,above:10pt,below:9pt,fs([参考文献：],7.5pt,font:sans,w:"bold"))
  set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:10.9pt,spacing:10.9pt)
  {slots.at("bib_manual", default: none)}
  for e in slots.bib_entries{
   let er=refs.at(e.key,default:none)
   block(width:100%,breakable:false,{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    pad(left:15pt,par({h(-15pt);if e.label!=none{e.label;h(.45em)};e.body;if e.lang!="en" and present(er){linebreak();fs(er,7.5pt,font:latin-serif)}}))
   })
  }
 }
}
