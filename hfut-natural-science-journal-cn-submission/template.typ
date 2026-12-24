#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let p(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let l=latin-serif.slice(0,5)
 let song=(..l,..zh-serif)
 let kai=(..l,..zh-kai)
 let fang=(..l,..zh-fangsong)
 let black=(..l,..zh-sans)
 let tf(v,z,ft:song,w:"regular")=text(v,size:z,font:ft,weight:w,top-edge:z,bottom-edge:0pt)
 let linebox(v,z,ft:song,w:"regular",a:0pt,b:0pt,g:5pt,ctr:false,sticky:false)=block(width:100%,above:a,below:b,sticky:sticky,{
  set par(first-line-indent:0pt,justify:not ctr,leading:g,spacing:g)
  if ctr{set text(overhang:false);align(center,tf(v,z,ft:ft,w:w))}else{tf(v,z,ft:ft,w:w)}
 })
 let mapped(k)={
  let d=(:)
  if p(f(k)){for ln in f(k).split("\n"){let q=ln.split("=");if q.len()>1 and p(q.first()){d.insert(q.first(),q.slice(1).join("="))}}}
  d
 }
 let cap=mapped("captions_en")
 let tableunit=mapped("table_unit")
 let bio=mapped("author_profiles")
 let corr=if p(f("corresponding")){f("corresponding").split("\n")}else{()}
 let en(x)=x.at("name_en",default:none)
 let az(x)=x.affiliation_list.map(r=>r.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let units=raw.map(x=>x.name).filter(p).dedup()
 let n(v)=str(units.position(x=>x==v)+1)
 let tr(v)={
  let x=raw.find(q=>q.name==v and p(q.at("name_en",default:none)))
  if x!=none{x.name_en}
 }
 let byline(enmode:false)={
  let who=if enmode{a.filter(x=>p(en(x)))}else{a}
  let relevant=who.map(az).flatten().dedup()
  let u=if enmode{units.filter(x=>x in relevant and p(tr(x)))}else{units}
  if who.len()>0{
   let names=who.map(x=>{
    let mk=if units.len()>1{az(x).filter(r=>r in u).map(n).join(",")}else{""}
    let star=""
    let name=if enmode{en(x)}else if x.name.contains(regex("^\\p{script=Han}{2}$")){x.name.clusters().join("  ")}else{x.name}
    [#name#if p(mk+star){super(mk+star)}]
   }).join(if enmode{", "}else{"，"})
   linebox(names,if enmode{10.5pt}else{14pt},ft:if enmode{l}else{kai},g:if enmode{5.5pt}else{4pt},a:if enmode{12pt}else{14pt},ctr:true,sticky:true)
   if u.len()>0{
    let v=u.map(r=>{if units.len()>1{n(r)+". "};if enmode{tr(r)}else{r}}).join(if enmode{[; ]}else{[；]})
    linebox([（#v）],7.5pt,ft:if enmode{l}else{song},g:4.5pt,a:5.25pt,b:if enmode{12pt}else{14pt},ctr:true,sticky:true)
   }
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set columns(gutter:21.2pt)
 set page(columns:2,paper:"a4",margin:(x:23mm,top:24mm,bottom:20mm),header:none,footer:none,numbering:none)
 set text(font:song,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:21pt,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
 let hc=(counter("hfut-h1"),counter("hfut-h2"),counter("hfut-h3"),counter("hfut-h4"))
 show heading:x=>context{
  let i=calc.min(x.level,4)-1
  let intro=i==0 and x.body==[引言] and hc.first().get().first()==0
  if not intro{hc.at(i).step()}
  for c in hc.slice(i+1){c.update(0)}
  context{
   let k=if intro{"0"}else{hc.slice(0,i+1).map(c=>str(c.get().first())).join(".")}
   linebox([#k#h(.95em)#x.body],if i==0{14pt}else{10.5pt},ft:(black,black,kai,song).at(i),w:if i < 2{"bold"}else{"regular"},a:if i==0{7.2pt}else{5.5pt},b:if i==0{5.5pt}else{4pt},sticky:true)
  }
 }
 set math.equation(numbering:"（1）",number-align:end+horizon)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:26%,stroke:.4pt),clearance:5pt,gap:4pt)
 show footnote.entry:set text(font:song,size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure:q=>context{
  let k=(if q.kind==table{"表"}else{"图"})+str(counter(figure.where(kind:q.kind)).get().first())
  let w=f("wide_floats")
  if p(w) and k in w.split("\n"){place(bottom+center,scope:"parent",float:true,clearance:7pt,q)}else{q}
 }
 show figure.caption:q=>context{
  let tab=q.kind==table
  let idx=q.counter.get().first()
  let en=cap.at((if tab{"表"}else{"图"})+str(idx),default:none)
  let unit=if tab{tableunit.at("表"+str(idx),default:none)}
  linebox({
   tf([#q.supplement #idx#h(.55em)#q.body],7.5pt,ft:black,w:"bold")
   if p(en){linebreak();tf([#if tab{[Table ]}else{[Fig.]}#idx#h(.55em)#en],7.5pt,ft:l)}
   if p(unit){linebreak();align(right,tf([单位：#unit],7.5pt))}
  },7.5pt,a:if tab{6pt}else{12pt},b:if tab{0pt}else{12pt},g:6.5pt,ctr:true,sticky:tab)
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2.4pt))
 show table.cell:set text(font:song,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
 show table:q=>{
  let hd=q.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not q.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:q.columns,align:q.align,inset:q.inset,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.4pt)),..q.children.slice(1),table.hline(stroke:.75pt))
  }else{q}
 }
 let private-matter()={
  let d=((([收稿日期：]),f("received")),(([修回日期：]),f("revised"))).filter(q=>p(q.last()))
  let data=()
  if d.len()>0{data.push(d.map(q=>[#tf(q.first(),7.5pt,ft:black,w:"bold")#q.last()]).join("；"))}
  if p(f("funding")){data.push([#tf([基金项目：],7.5pt,ft:black,w:"bold")#(f("funding"))])}
  let authors=a.filter(x=>p(bio.at(x.name,default:none)))
  if authors.len()>0{
   data.push([#tf([作者简介：],7.5pt,ft:black,w:"bold")#authors.map(x=>[#x.name#h(.14em)#(bio.at(x.name))#if x.name in corr{[，通信作者]}]).join(linebreak())])
  }
  if data.len()>0{
   footnote(numbering:_=>[],linebox(data.join(linebreak()),7.5pt,g:4.5pt));counter(footnote).update(0)
  }
 }
 let front={
 v(8pt)
 linebox(meta.title,22pt,w:"bold",g:5pt,ctr:true,sticky:true)
 byline()
 let data(label,val,enmode:false,b:0pt)=if p(val){
  let z=if enmode{10.5pt}else{9pt}
  let ll=tf(label,z,ft:if enmode{l}else{black},w:"bold")
  let r=linebox([#ll#val],z,ft:if enmode{l}else{song},g:if enmode{5.5pt}else{5pt},b:b)
  if enmode{r}else{pad(x:18pt,r)}
 }
 data([摘 要：],s("abstract"),b:6pt)
 if meta.keywords_list.len()>0{data([关键词：],meta.keywords_list.join("；"),b:6pt)}
 let codes=((([中图分类号：]),f("clc")),(([文献标识码：]),f("doc_mark"))).filter(x=>p(x.last()))
 if codes.len()>0{
  pad(x:18pt,linebox(codes.map(x=>[#tf(x.first(),9pt,ft:black,w:"bold")#x.last()]).join(h(2em)),9pt,g:5pt,b:10pt))
 }
 if p(f("title_en")){linebox(f("title_en"),14pt,ft:l,w:"bold",ctr:true,a:8pt,b:if a.len()==0{7pt}else{0pt},sticky:true)}
 byline(enmode:true)
 data([Abstract: ],s("abstract-en"),enmode:true,b:5.5pt)
 if meta.keywords_en_list.len()>0{data([Key words: ],meta.keywords_en_list.join("; "),enmode:true,b:5.5pt)}
 v(8pt)
 }
 context{
  if measure(front,width:464.91pt).height+16pt>717.17pt{
   set page(columns:1)
   front
   set page(columns:2)
  }else{place(top,scope:"parent",float:true,clearance:0pt,front)}
 }
 {
  if not meta.is_blind{private-matter()}
  s("body")
  if p(s("appendix")){linebox([附录],10.5pt,ft:black,a:7pt,sticky:true);s("appendix")}
  if not meta.is_blind and p(s("acknowledgements")){linebox([致谢],10.5pt,ft:black,a:7pt,sticky:true);s("acknowledgements")}
  if slots.bibliography not in (none,[],[ ]){
   linebox([\[参 考 文 献\]],10.5pt,ft:black,w:"bold",a:9pt,b:7pt,ctr:true,sticky:true)
   set text(size:7.5pt,font:song,top-edge:7.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
   {slots.at("bib_manual", default: none)}
   for e in slots.bib_entries{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    pad(left:15pt,par({h(-15pt);if e.label!=none{e.label;h(.35em)};e.body}))
   }
  }
 }
}
