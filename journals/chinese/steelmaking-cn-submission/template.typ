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
  if get("classification")!=""{linefield([中图分类号：#get("classification")])}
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
 if notes!=[]{place(bottom,float:true,clearance:12pt,notes)}
 let body=slots.at("body",default:[])
 let heads=body.fields().at("children",default:(body,)).filter(h=>h.func()==heading)
 set heading(numbering:(..n)=>if n.pos().len()<=3{n.pos().map(str).join(".")}else{str(n.pos().last())})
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
   show block.where(above:.35em):t=>if t.body.func()==align{block(width:100%,text(size:7.5pt/.85,t))}else{context align(center,text(font:latin-serif,size:9pt)[Fig. #if c.numbering!=none{c.counter.display(c.numbering)} #t.body]);parbreak()}
   c
  }
  set block(width:100%)
  f
 }
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):f=>{
  let parts=if f.body.func()==[].func(){f.body.children}else{()}
  let bilingual=f.caption!=none and parts.len()==2 and parts.first().func()==table
  show block.where(above:.35em):it=>if it.body.func()==align{block(width:100%,text(size:7.5pt/.85,it))}else if not bilingual{it}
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
 show figure.caption:set text(font:zh-strong,size:9pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show figure.caption:set align(center)
 show figure:set block(above:leading,below:leading)
 set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table:set text(size:9pt)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 set math.equation(numbering:"(1)")
 show math.equation.where(block:true):set block(above:leading,below:leading)
 slots.at("body",default:[])
 if has("appendix"){{
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
 if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
  block(width:100%,sticky:true,above:leading,below:leading,text(weight:"bold")[参考文献：])
  let entries=slots.at("bib_entries",default:())
  let overrides=get("reference_text").split("\n").map(x=>x.split("｜")).filter(v=>v.len()==2 and v.first()!="" and v.last()!="")
  if entries.len()>0 and overrides.len()>0{
   let manual=slots.at("bib_manual", default: none)
   render-bib(manual,size:9pt,leading:leading,entry-spacing:leading)
   let items=entries.map(e=>{let o=overrides.find(v=>v.first()==e.key);if o!=none{e.insert("body",text(o.last()));};e})
   render-bib(oni-bib-default(mode:"hanging",entries:items,leading:leading,entry-spacing:leading),size:9pt,hanging-indent:2em)
  }else{render-bib(slots.at("bibliography",default:[]),size:9pt,leading:leading,entry-spacing:leading,hanging-indent:2em)}
 }


}
