#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let authors=if meta.is_blind{()}else{meta.authors}
 let all=authors.map(a=>a.affiliation_list).flatten().filter(u=>u.name not in (none,""))
 let units=all.map(u=>u.name).dedup()
 let unit-en(n)=all.find(u=>u.name==n and u.at("name_en",default:"") not in ("",none))
 let song=latin-serif+zh-serif
 let kai=zh-kai
 let size=10.77pt
 let pitch=18pt
 let lead=pitch - size
 let en-name(a)=a.at("name_en",default:"")
 let byline(english:false)=authors.filter(a=>not english or en-name(a) not in (none,"")).map(a=>{
  let ids=a.affiliation_list.map(u=>units.position(n=>n==u.name)).filter(n=>n!=none).dedup().map(n=>str(n+1))
  [#if english{en-name(a)}else{a.name}#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
 }).join(if english{[, ]}else{[　]})
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(width:216mm,height:303mm,margin:(inside:33mm,outside:25mm,top:43mm,bottom:26mm),binding:left,
  header:context {
   set text(size:10.5pt,font:song)
   align(if calc.odd(counter(page).get().first()){left}else{right},[探索])
   line(length:100%,stroke:.5pt)
  },header-ascent:10mm,footer:context align(if calc.odd(counter(page).get().first()){right}else{left},[· #counter(page).display("1") ·]),numbering:none)
 set text(font:song,size:size,top-edge:size,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
 set heading(numbering:(..nums)=>{
  let d=nums.pos()
  if get("headings",default:"arabic")=="chinese"{
   if d.len()==1{numbering("一、",d.last())}else if d.len()==2{numbering("（一）",d.last())}else{numbering("1.",d.last())}
  }else{d.map(str).join(".")}
 })
 show heading:h=>block(width:100%,sticky:true,above:lead,below:lead,{
  set par(first-line-indent:0pt)
  set text(font:if h.level==1{zh-sans}else{kai},size:size,weight:if h.level==1{"bold"}else{"regular"})
  h
 })
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 let linefield(body,fs:10.5pt,face:song,weight:"regular",where:left,gap:lead)=if body not in (none,"",[],[ ]){
  block(width:100%,above:gap,below:gap,align(where,{
   set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
   set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
   body
  }))
 }
 let note-field(label,value)=if value not in (none,""){linefield([#strong(label)#value],fs:9pt,gap:3pt)}
 if not meta.is_blind and (get("author_info") not in ("",none) or get("funding") not in ("",none)){
  place(bottom,float:true,clearance:8pt,block(width:100%,{
   line(length:35%,stroke:.5pt)
   note-field([基金项目：],get("funding"))
   note-field([作者简介：],get("author_info"))
  }))
 }
 linefield(meta.title,fs:18.73pt,face:zh-serif,weight:"bold",where:center,gap:10pt)
 if get("subtitle") not in ("",none){linefield([——#get("subtitle")],fs:14.75pt,face:zh-serif,weight:"bold",where:center,gap:3pt)}
 if authors.len()>0{
  linefield(byline(),fs:11.84pt,face:zh-fangsong,where:center,gap:8pt)
  if units.len()>0{linefield([（#units.enumerate().map(((i,u))=>if units.len()>1{[#(i+1). #u]}else{u}).join([；])）],fs:8.83pt,face:kai,where:center,gap:4pt)}
 }
 if has("abstract"){linefield([#strong[摘　要：]#slots.abstract],fs:8.83pt,face:zh-fangsong)}
 if meta.keywords_list.len()>0{linefield([#strong[关键词：]#meta.keywords_list.join("；")],fs:8.83pt,face:zh-fangsong)}
 let clc=get("classification")
 let dc=get("document_code")
 if clc not in ("",none) or dc not in ("",none){linefield([#if clc not in ("",none){[#strong[中图分类号：]#clc]}#h(2em)#if dc not in ("",none){[#strong[文献标识码：]#dc]}],fs:10.5pt)}
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:10pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
 set figure(numbering:"1",gap:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):f=>{
  set figure.caption(position:top)
  show block:set block(breakable:true)
  block(width:100%,breakable:true,f)
 }
 set figure.caption(separator:h(.7em))
 show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,{
  set text(size:10.5pt,weight:"bold")
  set par(first-line-indent:0pt)
  c
 }))
 show figure:set block(above:lead,below:lead)
 set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
 set math.equation(numbering:"(1)")
 show math.equation.where(block:true):set block(above:lead,below:lead)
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
 let entries=slots.at("bib_entries",default:())
 if has("bibliography") or entries.len()>0{
  block(width:100%,sticky:true,above:lead,below:lead,text(font:zh-sans,weight:"bold",size:10.5pt)[参考文献：])
  let overrides=get("reference_text").split("\n").map(x=>x.split("｜")).filter(v=>v.len()==2 and v.first()!="" and v.last()!="")
  if entries.len()>0 and overrides.len()>0{
   let items=entries.map(e=>{let o=overrides.find(v=>v.first()==e.key);if o!=none{e.insert("body",text(o.last())); if e.label==none{e.insert("label",[\[#e.index\]])}};e})
   render-bib(slots.at("bib_manual", default: none),size:8.83pt,leading:7.5pt,entry-spacing:7.5pt)
   render-bib(oni-bib-default(mode:"hanging",entries:items,leading:5pt,entry-spacing:5pt),size:8.83pt)
  }else{render-bib(slots.at("bibliography",default:[]),size:8.83pt,leading:7.5pt,entry-spacing:7.5pt)}
 }
 if has("abstract-en") or get("title_en") not in ("",none){
  if get("title_en") not in ("",none){linefield(get("title_en"),fs:12.23pt,face:latin-serif,weight:"bold",where:center,gap:8pt)}
  if authors.any(a=>en-name(a) not in ("",none)){linefield(byline(english:true),fs:10.29pt,face:latin-serif,where:center,gap:4pt)}
  let eu=units.enumerate().map(((i,u))=>{let e=unit-en(u);if e==none{[]}else{[#if units.len()>1{[#(i+1). ]}#e.name_en]}}).filter(x=>x!=[])
  if eu.len()>0{linefield([(#eu.join([; ]))],fs:8.83pt,face:latin-serif,where:center,gap:4pt)}
  if has("abstract-en"){linefield([#strong[Abstract:] #slots.at("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{linefield([#strong[Key words:] #meta.keywords_en_list.join(", ")],face:latin-serif)}
 }
}
