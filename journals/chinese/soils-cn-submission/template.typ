#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
 show:oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let authors=if meta.is_blind{()}else{meta.authors}
 let song=zh-serif
 let af(a)=a.affiliation_list.map(u=>u.name).filter(n=>n not in ("",none)).dedup()
 let size=10.5pt
 let leading=9.5pt
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(x:25mm,y:30mm),header:block(width:100%,{align(center,text(size:12pt,font:zh-strong,weight:"bold")[土壤（Soils）]);line(length:100%,stroke:.35pt)}),header-ascent:15.3pt,footer:context align(right,text(size:12pt,counter(page).display("1"))),footer-descent:25.85pt,numbering:none)
 set text(font:song,size:size,top-edge:size,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
 let linefield(x,fs:size,where:left,weight:"regular",face:song,gap:leading)=if x not in (none,"",[],[ ]){
  block(width:100%,above:gap,below:gap,align(where,{
   set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
   set par(first-line-indent:0pt,leading:20pt - fs,spacing:20pt - fs,justify:false)
   x
  }))
 }
 let us=authors.map(af).flatten().dedup()
 let index(a)=af(a).map(u=>str(us.position(v=>v==u)+1))
 if not meta.is_blind and (get("funding")!="" or get("author_bio")!="" or authors.any(a=>a.at("corresponding",default:false) and a.at("email",default:"")!="")){
  place(bottom,float:true,clearance:12pt,block(width:100%,{
   line(length:35%,stroke:.5pt)
   if get("funding")!=""{linefield([①基金项目：#get("funding")],fs:9pt,gap:3pt)}
   for a in authors.filter(a=>a.at("corresponding",default:false) and a.at("email",default:"")!=""){linefield([\* 通讯作者（#a.email）],fs:9pt,gap:3pt)}
   if get("author_bio")!=""{linefield([#strong[作者简介：] #get("author_bio")],fs:9pt,gap:3pt)}
  }))
 }
 let corr(a)=a.at("corresponding",default:false)
 let byline(english:false)=authors.filter(a=>not english or a.at("name_en",default:"") not in ("",none)).map(a=>[#if english{a.name_en}else{a.name}#if (us.len()>1 and index(a).len()>0) or corr(a){super([#if us.len()>1{index(a).join(",")}#if corr(a){text("*")}])}]).join(if english{[, ]}else{[，]})
 linefield([#meta.title#if not meta.is_blind and get("funding")!=""{super[①]}],fs:18pt,face:zh-strong,weight:"bold",gap:23.4pt)
 if get("subtitle")!=""{linefield([——#get("subtitle")],face:zh-fangsong,fs:15pt,gap:5pt)}
 if authors.len()>0{linefield(byline(),fs:10.5pt,gap:4pt)}
 if us.len()>0{linefield([(#us.enumerate().map(((i,u))=>if us.len()>1{[#(i+1) #u]}else{u}).join([；]))],fs:9pt,gap:4pt)}
 if has("abstract"){linefield([#text(font:zh-strong,weight:"bold")[摘　要：] #slots.abstract],fs:9pt,gap:5pt)}
 if meta.keywords_list.len()>0{linefield([#text(font:zh-strong,weight:"bold")[关键词：] #meta.keywords_list.join("；")],fs:9pt,gap:3pt)}
 if get("classification")!="" or get("document_code")!=""{linefield([#if get("classification")!=""{[#text(font:zh-strong,weight:"bold")[中图分类号：] #get("classification")]}#if get("document_code")!=""{[#if get("classification")!=""{h(1em)}#text(font:zh-strong,weight:"bold")[文献标志码：] #get("document_code")]}],fs:9pt,gap:3pt)}
 if get("title_en")!=""{linefield(get("title_en"),face:latin-serif,weight:"bold",fs:12pt,gap:5pt)}
 if authors.any(a=>a.at("name_en",default:"") not in ("",none)){
  linefield(byline(english:true),face:latin-serif,fs:9pt,gap:3pt)
  let eu=us.enumerate().map(((i,u))=>{
   let v=authors.map(a=>a.affiliation_list).flatten().find(v=>v.name==u and v.at("name_en",default:"") not in ("",none))
   if v!=none{if us.len()>1{[#(i+1) #v.name_en]}else{v.name_en}}
  }).filter(v=>v!=none)
  if eu.len()>0{linefield([(#eu.join([; ]))],face:latin-serif,fs:9pt,gap:3pt)}
 }
 if has("abstract-en"){linefield([#strong[Abstract:] #slots.at("abstract-en")],face:latin-serif,fs:9pt,gap:3pt)}
 if meta.keywords_en_list.len()>0{linefield([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:9pt,gap:3pt)}
 set heading(numbering:"1.1")
 show heading:x=>if x.level==3{
  set text(font:song,size:10pt,weight:"regular")
  context [#if x.numbering!=none{[#numbering(x.numbering,..counter(heading).at(x.location()))#h(.6em)]}#x.body#h(2em)]
 }else{
  block(width:100%,sticky:true,above:leading,below:leading,{
   set par(first-line-indent:0pt)
   align(left,text(font:if x.level<=2{zh-strong}else{song},size:if x.level==1{12pt}else if x.level==2{10.5pt}else{10pt},weight:if x.level<=2{"bold"}else{"regular"},x))
  })
 }
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 set footnote(numbering:"1")
 set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:10pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
 set figure(numbering:"1",gap:6pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):f=>{
  show figure.caption.where(position:bottom):c=>{
   show block.where(above:.35em):t=>if t.body.func()==align{t}else{context align(center,text(font:latin-serif,size:9pt)[Fig.#if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()}
   c
  }
  f
 }
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):f=>{
  let parts=if f.body.func()==[].func(){f.body.children}else{()}
  let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
  show block.where(above:.35em):it=>if it.body.func()==align{block(width:100%,align(left,text(size:7.5pt / .85,it)))}else if not bilingual{it}
  show figure.caption.where(position:top):c=>block(width:100%,sticky:true,align(center,{
   c
   if bilingual{
    show block.where(above:.35em):it=>if it.body.func()!=align{context align(center,text(font:latin-serif,size:9pt)[Table #if c.numbering!=none{c.counter.display(c.numbering)} #it.body])}
    parts.last()
   }
  }))
  show block:set block(breakable:true)
  block(width:100%,breakable:true,f)
 }
 set figure.caption(separator:h(.6em))
 show figure.caption:set text(size:9pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show figure.caption:set align(center)
 show figure:set block(above:leading,below:leading)
 set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table:set text(size:9pt)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 set math.equation(numbering:"(1)")
 show math.equation.where(block:true):set block(above:leading,below:leading)
 let body=slots.at("body",default:[])
 let ns=body.fields().at("children",default:(body,))
 let run=()
 let flush-run(xs)=if xs.len()>0{par(first-line-indent:0pt,xs.join())}
 for n in ns{
  if n.func()==heading and n.depth==3{
   flush-run(run)
   run=(n,)
  }else if run.len()>0{
   if n.func() in (heading,figure,table,math.equation) or (n.func()==parbreak().func() and run.len()>1){
    flush-run(run)
    run=()
    n
   }else if run.len()==1 and n.func() in (parbreak().func(),[ ].func()){
   }else{
    run.push(n)
   }
  }else{n}
 }
 flush-run(run)
 if has("appendix"){render-appendix(slots.appendix)}
 if not meta.is_blind and has("acknowledgements"){linefield([致谢：#slots.acknowledgements],face:zh-fangsong,fs:10.5pt,gap:leading)}
 if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
  block(width:100%,sticky:true,above:leading,below:leading,text(size:10.5pt,weight:"bold")[参考文献：])
  let entries=slots.at("bib_entries",default:())
  let overrides=get("reference_text").split("\n").map(x=>x.split("｜")).filter(v=>v.len()==2 and v.first()!="" and v.last()!="")
  if entries.len()>0 and overrides.len()>0{
   let manual=slots.at("bib_manual", default: none)
   render-bib(manual,size:9pt,leading:11pt,entry-spacing:11pt)
   let items=entries.map(e=>{let o=overrides.find(v=>v.first()==e.key);if o!=none{e.insert("body",text(o.last()));if e.label==none{e.insert("label",[\[#e.index\]])}};e})
   render-bib(oni-bib-default(mode:"hanging",entries:items,leading:11pt,entry-spacing:11pt),size:9pt,hanging-indent:2em)
  }else{render-bib(slots.at("bibliography",default:[]),size:9pt,leading:11pt,entry-spacing:11pt,hanging-indent:2em)}
 }
}
