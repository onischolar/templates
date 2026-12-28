#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let authors=if meta.is_blind{()}else{meta.authors}
 let song=zh-serif
 let af(a)=a.affiliation_list.map(u=>u.name).filter(n=>n not in ("",none)).dedup()
 let size=10.5pt
 let leading=5.5pt
 set document(title:meta.title,author:authors.map(a=>a.name))
 let frame=(paper:"a4",margin:(x:25mm,y:24mm),header:none,footer:context align(center,counter(page).display("1")),numbering:none)
 set page(..frame,columns:1)
 set text(font:song,size:size,top-edge:size,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
 let linefield(x,fs:size,where:left,weight:"regular",face:song,gap:leading)=if x not in (none,"",[],[ ]){
  block(width:100%,above:gap,below:gap,align(where,{
   set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:where==left)
   x
  }))
 }
 let us=authors.map(af).flatten().dedup()
 let index(a)=af(a).map(u=>str(us.position(v=>v==u)+1))
 let corr(a)=a.at("corresponding",default:false)
 let byline(english:false)=authors.filter(a=>not english or a.at("name_en",default:"") not in ("",none)).map(a=>[#if english{a.name_en}else{a.name}#if (us.len()>1 and index(a).len()>0) or corr(a){super([#if corr(a){text("*")}#if us.len()>1{index(a).join(",")}])}]).join(if english{[, ]}else{[，]})
 let front=block(width:100%,{
  linefield(meta.title,fs:18pt,weight:"bold",where:center,face:zh-strong,gap:8pt)
  if authors.len()>0{linefield(byline(),where:center,fs:12pt,gap:4pt)}
  if us.len()>0{linefield([(#us.enumerate().map(((i,u))=>if us.len()>1{[#(i+1). #u]}else{u}).join([；]))],where:center,fs:10pt,gap:3pt)}
  if has("abstract"){linefield([#strong[摘要：] #slots.abstract])}
  if meta.keywords_list.len()>0{linefield([#strong[关键词：] #meta.keywords_list.join("；")])}
  if get("classification")!="" or get("document_code")!=""{linefield([#if get("classification")!=""{[中图分类号：#get("classification")]}#if get("document_code")!=""{[　文献标志码：#get("document_code")]}])}
  if get("title_en")!=""{linefield(get("title_en"),face:latin-serif,weight:"bold",fs:13pt,where:center)}
  if authors.any(a=>a.at("name_en",default:"") not in ("",none)){
   linefield(byline(english:true),face:latin-serif,where:center,gap:4pt)
   let eu=us.enumerate().map(((i,u))=>{
    let v=authors.map(a=>a.affiliation_list).flatten().find(v=>v.name==u and v.at("name_en",default:"") not in ("",none))
    if v!=none{if us.len()>1{[#(i+1). #v.name_en]}else{v.name_en}}
   }).filter(v=>v!=none)
   if eu.len()>0{linefield([(#eu.join([; ]))],face:latin-serif,where:center,fs:10pt,gap:3pt)}
  }
  if has("abstract-en"){linefield([#strong[Abstract:] #slots.at("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{linefield([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
 })
 let notes=if not meta.is_blind and (get("funding")!="" or get("author_bio")!="" or get("corresponding_bio")!="" or authors.any(a=>a.at("email",default:"")!="")){block(width:100%,{
  line(length:35%,stroke:.5pt)
  if get("funding")!=""{linefield([#strong[基金项目：] #get("funding")],fs:8.5pt,gap:3pt)}
  if get("author_bio")!=""{linefield([#strong[作者简介：] #get("author_bio")],fs:8.5pt,gap:3pt)}
  if get("corresponding_bio")!=""{linefield([#strong[\*通信作者：] #get("corresponding_bio")],fs:8.5pt,gap:3pt)}
  for a in authors.filter(a=>a.at("email",default:"")!=""){linefield([#a.name：#a.email],fs:8.5pt,gap:3pt)}
 })}else{[]}
 front
 let body=slots.at("body",default:[])
 let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
 set heading(numbering:"1.1")
 show heading:x=>block(width:100%,sticky:true,above:leading,below:leading,{
  set par(first-line-indent:0pt)
  align(left,text(font:zh-strong,size:size,weight:"bold",x))
 })
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 set footnote(numbering:"①")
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
   show block.where(above:.35em):t=>if t.body.func()==align{t}else{context align(center,text(font:latin-serif,size:7.5pt)[Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()}
   c
  }
  f
 }
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):f=>{
  let parts=if f.body.func()==[].func(){f.body.children}else{()}
  let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
  show block.where(above:.35em):it=>if not bilingual or it.body.func()==align{it}
  show figure.caption.where(position:top):c=>block(width:100%,sticky:true,align(center,{
   c
   if bilingual{
    show block.where(above:.35em):it=>if it.body.func()!=align{context align(center,text(font:latin-serif,size:7.5pt)[Table #if c.numbering!=none{c.counter.display(c.numbering)} #it.body])}
    parts.last()
   }
  }))
  show block:set block(breakable:true)
  block(width:100%,breakable:true,f)
 }
 set figure.caption(separator:h(.6em))
 show figure.caption:set text(size:7.5pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show figure.caption:set align(center)
 show figure:set block(above:leading,below:leading)
 set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table:set text(size:7.5pt)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 set math.equation(numbering:"(1)")
 show math.equation.where(block:true):set block(above:leading,below:leading)
 slots.at("body",default:[])
 if has("appendix"){
    let appendix-content = slots.appendix
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
 if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
  block(width:100%,sticky:true,above:leading,below:leading,text(weight:"bold")[参考文献：])
  let entries=slots.at("bib_entries",default:())
  let overrides=get("reference_text").split("\n").map(x=>x.split("｜")).filter(v=>v.len()==2 and v.first()!="" and v.last()!="")
  let translations=get("translated_refs").split("\n").map(x=>x.split("｜")).filter(v=>v.len()==2 and v.first()!="" and v.last()!="")
  if entries.len()>0 and (overrides.len()>0 or translations.len()>0){
   let manual=slots.at("bib_manual", default: none)
   render-bib(manual,size:7.5pt,leading:leading,entry-spacing:leading)
   let items=entries.map(e=>{let o=overrides.find(v=>v.first()==e.key);if o!=none{e.insert("body",text(o.last()));};let tr=translations.find(v=>v.first()==e.key);if tr!=none{e.insert("body",[#e.body#linebreak()#text(font:latin-serif,tr.last())])};e})
   render-bib(oni-bib-default(mode:"hanging",entries:items,leading:leading,entry-spacing:leading),size:7.5pt,hanging-indent:2em)
  }else{render-bib(slots.at("bibliography",default:[]),size:7.5pt,leading:leading,entry-spacing:leading,hanging-indent:2em)}
 }
 if not meta.is_blind{
  notes
  if get("postal_address")!=""{linefield([通信地址：#get("postal_address")],fs:9pt,gap:3pt)}
  if get("telephone")!=""{linefield([联系电话：#get("telephone")],fs:9pt,gap:3pt)}
  if get("qq")!=""{linefield([QQ：#get("qq")],fs:9pt,gap:3pt)}
 }

}
