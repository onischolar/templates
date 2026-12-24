
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let z=10.5pt
 let g=20.6pt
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
    [#if en{x.name_en}else{x.name}#if p(mark){super(mark)}]
   }).join(if en{", "}else{"，"})
   lline(names,10.5pt,face,above:4pt,below:8pt)
  }
  if shown.len()>0{
   let group=shown.map(u=>[#n(u). #if en{tr(u)}else{u}]).join(if en{[; ]}else{[；]})
   lline([( #group )],9pt,if en{latin-serif}else{font},below:9pt)
  }
 }
 let ecaps=(:)
 if p(f("captions_en")){
  for ln in f("captions_en").split("\n"){
   let q=ln.split("=")
   if q.len()>1 and p(q.first()){ecaps.insert(q.first(),q.slice(1).join("="))}
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 let mast=context{
  let pg=counter(page).get().at(0,default:1)
  set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt,justify:false)
  place(bottom+center,dy:3pt,line(length:100%-11.4pt,stroke:if calc.rem(pg,2)==1 and pg>1{.25pt}else{.75pt}))
  let pp=move(dy:-7.4pt,gtext([·#(pg)·],9pt,latin-serif))
  pad(x:5.7pt,if pg==1{
   gtext([电子元件与材料],15.5pt,zh-sans)
   linebreak()
   gtext([Electronic Components and Materials],15.5pt,latin-serif,weight:"bold")
  }else if calc.rem(pg,2)==1{
   let st=if p(f("running_title")){f("running_title")}else{meta.title}
   let line=[#if a.len()>0{a.first().name+(if a.len()>1{"等："}else{"："})}#st]
   grid(columns:(1fr,auto),gutter:15pt,align:(left,right),move(dy:-4.3pt,gtext(line,7.5pt,font)),move(dx:-1.6pt,pp))
  }else{
   grid(columns:(auto,1fr),gutter:15pt,align:(left,right),move(dx:8pt,pp),move(dx:6.7pt,dy:-2.4pt,gtext([电子元件与材料],13.5pt,zh-sans)))
  })
 }
 set page(paper:"a4",margin:(x:51pt,top:85.05pt,bottom:62.35pt),header-ascent:13.05pt,header:mast,footer:none,numbering:none,columns:2)
 set columns(gutter:21.2pt)
 set text(font:font,size:z,top-edge:z,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:g,spacing:g,justify:true)
 let hs=(counter("epc-h1"),counter("epc-h2"),counter("epc-h3"),counter("epc-h4"))
 show heading:x=>{
  let i=calc.min(x.level,4)-1
  context{
   let intro=i==0 and hs.first().get().at(0,default:0)==0 and [引言]==x.body
   if not intro{hs.at(i).step()}
   for c in hs.slice(i+1){c.update(0)}
   context{
    let n=hs.slice(0,i+1).map(c=>str(c.get().at(0,default:0))).join(".")
    block(sticky:true,above:if i==0{8pt}else{6pt},below:6pt,{
     set par(first-line-indent:0pt,justify:false)
     gtext([#if not intro{n;h(.8em)}#x.body],if i==0{11.5pt}else{10.5pt},zh-sans,weight:if i < 2{"bold"}else{"regular"})
    })
   }
  }
 }
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.4pt),clearance:5pt,gap:6.25pt)
 show footnote.entry:set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:6.25pt,spacing:6.25pt)
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f => {
   if f.scope == "parent" { f }
   else {
     if f.caption != none { block(width:100%,sticky:true,below:f.gap,align(center,f.caption)) }
     set align(center)
     show block:set block(breakable:true)
     f.body
   }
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
 show table.cell:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.42pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let field(label,arg,en:false,space:22.1pt)=if p(arg){
  set text(font:if en{latin-serif}else{font},size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:space,spacing:space,justify:true)
  block(width:100%,pad(x:26.7pt,par([#if en{strong(label)}else{lab(label)}#arg])))
 }
 place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,{
  v(45.5pt)
  pad(x:5.7pt,lline(meta.title,20pt,zh-sans,below:14pt))
  authors()
  if p(s("abstract")){field([摘  要：],s("abstract"))}
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
  field([中图分类号：],f("clc"))
  if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
   v(9pt)
   if p(f("title_en")){lline(f("title_en"),13pt,latin-serif,below:12pt,weight:"bold")}
   authors(en:true)
   if p(s("abstract-en")){field([Abstract: ],s("abstract-en"),en:true,space:6.55pt)}
   if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "),en:true,space:6.55pt)}
  }
  v(5pt)
 }))
 if not meta.is_blind{
  let val=((([基金项目：]),f("funding")),(([收稿日期：]),f("received")),(([通信作者：]),f("correspondence")),(([第一作者：]),f("first_author")))
  let notes=val.filter(q=>p(q.last())).map(q=>[#q.first()#q.last()])
  if notes.len()>0{
   footnote(numbering:_=>[],notes.join(linebreak()))
   counter(footnote).update(0)
  }
 }
 {
  s("body")
  if p(s("appendix")){block(sticky:true,above:7pt,below:6pt,gtext([附录],11.5pt,zh-sans));s("appendix")}
  if not meta.is_blind and p(s("acknowledgements")){s("acknowledgements")}
  if slots.bibliography not in (none,[]){
   block(sticky:true,above:7pt,below:6pt,gtext([参考文献],11.5pt,zh-sans))
   set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
   slots.at("bib_manual", default: none)
   for e in slots.bib_entries{
    block(width:100%,below:6.25pt,{
     if e.target!=none{[#metadata(none)#label(e.target)]}
     pad(left:14.4pt,par(h(-14.4pt)+(if e.label!=none{[#e.label#h(.4em)]}else{[]})+e.body))
    })
   }
  }
 }
}
