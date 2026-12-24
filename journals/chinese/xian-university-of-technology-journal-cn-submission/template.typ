#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let z=10.5pt
 let g=5.12pt
 let font=(..latin-serif,..zh-serif)
 let gtext(t,s,f,weight:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:weight,t)
 let lab(t)=text(font:zh-sans,weight:"bold",t)
 let lline(t,s,ff,above:0pt,below:0pt,weight:"regular")=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  align(center,gtext(t,s,ff,weight:weight))
 })
 let exact(a)=a.affiliation_list.map(x=>x.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let us=raw.map(x=>x.name).filter(p).dedup()
 let n(u)=str(us.position(x=>x==u)+1)
 let tr(u)={
  let q=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
  if q!=none{q.name_en}
 }
 let authors(en:false)={
  let xx=if en{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let used=xx.map(exact).flatten().dedup()
  let shown=if en{us.filter(u=>u in used and p(tr(u)))}else{us}
  let face=if en{latin-serif}else{zh-sans}
  if xx.len()>0{
   let names=xx.map(x=>{
    let nums=exact(x).filter(u=>u in shown)
    let indices=nums.map(n)
    let mark=indices.join(",")
    [#if en{x.name_en}else{x.name}#if shown.len()>1 and p(mark){super(mark)}]
   }).join(if en{", "}else{"，"})
   lline(names,10.5pt,face,above:3pt,below:4pt)
  }
  if shown.len()>0{
   let group=shown.map(u=>{if shown.len()>1{n(u)+". "};if en{tr(u)}else{u}}).join(if en{[; ]}else{[；]})
   lline([( #group )],9pt,if en{latin-serif}else{font},below:5pt)
  }
 }
 let ref-en=(:)
 if p(f("ref_en")){for ln in f("ref_en").split("\n"){let q=ln.split("=");if q.len()>1 and p(q.first()){ref-en.insert(q.first(),q.slice(1).join("="))}}}
 let ecaps=(:)
 if p(f("captions_en")){
  for ln in f("captions_en").split("\n"){
   let q=ln.split("=")
   if q.len()>1 and p(q.first()){ecaps.insert(q.first(),q.slice(1).join("="))}
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(columns:2,paper:"a4",margin:(x:21mm,top:24mm,bottom:24mm),header:none,footer:none,numbering:none)
 set text(font:font,size:z,top-edge:z,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:g,spacing:g,justify:true)
 let hs=(counter("xaut-h1"),counter("xaut-h2"),counter("xaut-h3"),counter("xaut-h4"))
 show heading:x=>{
  let i=calc.min(x.level,4)-1
  context{
   let intro=i==0 and hs.first().get().at(0,default:0)==0 and [引言]==x.body
   if not intro{hs.at(i).step()}
   for c in hs.slice(i+1){c.update(0)}
   context{
    let n=hs.slice(0,i+1).map(c=>str(c.get().at(0,default:0))).join(".")
    if not intro {block(sticky:true,above:if i==0{8pt}else{6pt},below:6pt,{
     set par(first-line-indent:0pt,justify:false)
     gtext([#if not intro{if i==2{str(hs.at(i).get().first())+")"}else if i==3{numbering("a",hs.at(i).get().first())+")"}else{n};h(.8em);x.body}],if i==0{11.5pt}else{10.5pt},zh-sans,weight:if i < 2{"bold"}else{"regular"})
    })}
   }
  }
 }
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:45mm,stroke:.4pt),clearance:5pt,gap:6.25pt)
 show footnote.entry:set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:6.25pt,spacing:6.25pt)
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure:gfig=>context {
  let selected=f("wide_floats")
  let k=(if gfig.kind==table{"表"}else{"图"})+str(counter(figure.where(kind:gfig.kind)).get().first())
  let figure-line = z + g
  if p(selected) and k in selected.split("\n") {
   place(bottom+center,scope:"parent",float:true,clearance:if gfig.kind==image{figure-line}else{6pt},gfig)
  } else if gfig.kind==image {
   if gfig.placement==none {
    set block(above:figure-line,below:figure-line);gfig
   } else {
    set place(clearance:calc.max(figure-line.to-absolute(),place.clearance.to-absolute()))
    gfig
   }
  } else {gfig}
 }
 show figure.caption:x=>context {
  let idx=x.counter.get().at(0,default:1)
  let tab=x.kind==table
  let vid=str(idx)
  let k=(if tab{"表"}else{"图"})+vid
  let t=ecaps.at(k,default:none)
  block(width:100%,sticky:tab,above:5pt,below:5pt,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
   align(center,{
    gtext([#k#h(.65em)#x.body],10pt,zh-sans,weight:"bold")
    if p(t){linebreak();gtext([#if tab{[Table]}else{[Fig.]}#h(.4em)#vid#h(.65em)#t],9pt,latin-serif)}
   })
  })
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.42pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let field(label,arg,en:false,space:5pt)=if p(arg){
  set text(font:if en{latin-serif}else{font},size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:space,spacing:space,justify:true)
  block(width:100%,pad(x:0pt,par([#if en{strong(label)}else{lab(label)}#arg])))
 }

 set columns(gutter:12mm)
 let val=((([基金项目：]),f("funding")),(([收稿日期：]),f("received")),(([通信作者：]),f("correspondence")),(([作者简介：]),f("first_author")),(([导师简介：]),f("advisor")))
  let notes=val.filter(q=>p(q.last())).map(q=>[#q.first()#q.last()])
 place(top,scope:"parent",float:true,clearance:0pt,{
 lline(meta.title,18pt,zh-sans,below:7pt)
 authors()
 if p(s("abstract")){field([摘  要：],s("abstract"))}
 if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
 field([中图分类号：],f("clc"))
 field([文献标志码：],f("doc_mark"))

 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(5pt)
  if p(f("title_en")){lline(f("title_en"),13pt,latin-serif,below:5pt,weight:"bold")}
  authors(en:true)
  if p(s("abstract-en")){field([Abstract: ],s("abstract-en"),en:true,space:6.55pt)}
  if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "),en:true,space:6.55pt)}
 }
 v(5pt)
 })
 if not meta.is_blind and notes.len()>0{place(bottom,scope:"parent",float:true,clearance:5pt,block(width:100%,{
   set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:6.25pt,spacing:6.25pt,justify:false)
   line(length:45mm,stroke:.4pt);v(6.25pt)
   notes.join(linebreak())
  }))}
 {
  s("body")
  if not meta.is_blind and p(s("acknowledgements")){s("acknowledgements")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
   block(sticky:true,above:7pt,below:6pt,gtext([参考文献],11.5pt,zh-sans))
   set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
   render-bib((slots.at("bib_manual", default: none)))
   for e in slots.bib_entries{
    block(width:100%,below:6.25pt,{
     if e.target!=none{[#metadata(none)#label(e.target)]}
     let k=if e.key!=""{e.key}else{""}
     let bz=ref-en.at(k,default:none)
     pad(left:14.4pt,par({h(-14.4pt);if e.label!=none{e.label;h(.4em)};e.body;if e.lang=="zh" and p(bz){linebreak();text(font:latin-serif,bz)}}))
    })
   }
  }
  if p(s("appendix")){block(sticky:true,above:7pt,below:6pt,gtext([附录],11.5pt,zh-sans));s("appendix")}
 }
}
