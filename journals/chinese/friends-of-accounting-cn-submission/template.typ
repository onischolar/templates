#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let authors=if meta.is_blind{()}else{meta.authors}
 let song=zh-serif
 let af(a)=a.affiliation_list.map(u=>u.name).filter(n=>n not in ("",none)).dedup()
 let size=12pt
 let leading=8pt
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),header:none,footer:context align(center,counter(page).display("1")),numbering:none)
 set text(font:song,size:size,top-edge:size,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
 let linefield(x,fs:size,where:left,weight:"regular",face:song,gap:leading)=if x not in (none,"",[],[ ]){
  block(width:100%,above:gap,below:gap,align(where,{
   set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:where==left)
   x
  }))
 }
 let private(tag,k)=if get(k) not in ("",none){linefield([#strong(tag)#get(k)],fs:12pt,gap:3pt)}
 if not meta.is_blind and (get("funding")!="" or get("author_bio")!="" or get("contact_address")!="" or get("contact_phone")!="" or authors.any(a=>a.at("email",default:"") not in ("",none))){
  place(bottom,float:true,clearance:12pt,block(width:100%,{
   line(length:35%,stroke:.5pt)
   private([基金项目：],"funding")
   private([作者简介：],"author_bio")
   private([通信地址：],"contact_address")
   private([联系电话：],"contact_phone")
   for a in authors{if a.at("email",default:"") not in ("",none){linefield([#a.name，电子信箱：#a.email],fs:12pt,gap:3pt)}}
  }))
 }
 linefield(meta.title,weight:"bold",where:center,gap:8pt)
 if get("subtitle") not in ("",none){linefield([——#get("subtitle")],weight:"bold",where:center,gap:3pt)}
 if authors.len()>0{
  let us=authors.map(af).flatten().dedup()
  if us.len()<=1{
   linefield([#if us.len()==1{[#us.first()　]}#authors.map(a=>a.name).join("　")],where:center,gap:6pt)
  }else{
   linefield(us.enumerate().map(((i,u))=>[#(i+1). #u]).join([；]),where:center,gap:3pt)
   linefield(authors.map(a=>{let ix=af(a).map(u=>str(us.position(v=>v==u)+1));[#a.name#if ix.len()>0{super(ix.join(","))}]}).join([　]),where:center,gap:3pt)
  }
 }
 if has("abstract"){linefield([#strong[【摘 要】] #slots.abstract])}
 if meta.keywords_list.len()>0{linefield([#strong[【关键词】] #meta.keywords_list.join("；")])}
 if get("classification") not in ("",none) or get("document_code") not in ("",none){
  linefield([#if get("classification") not in ("",none){[#strong[【中图分类号】] #get("classification")]}#h(2em)#if get("document_code") not in ("",none){[#strong[【文献标识码】] #get("document_code")]}])
 }
 set heading(numbering:(..n)=>{
  let d=n.pos()
  if d.len()==1{numbering("一、",d.last())}else if d.len()==2{numbering("（一）",d.last())}else if d.len()==3{numbering("1.",d.last())}else{numbering("（1）",d.last())}
 })
 show heading:x=>block(width:100%,sticky:true,above:leading,below:leading,{
  set par(first-line-indent:0pt)
  align(if x.level==1{center}else{left},text(size:size,weight:"bold",x))
 })
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 set footnote(numbering:"1")
 set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:10pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
 set figure(numbering:"1",gap:6pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):f=>{
  set figure.caption(position:top)
  show block:set block(breakable:true)
  block(width:100%,breakable:true,f)
 }
 set figure.caption(separator:h(.6em))
 show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,{
  set text(size:12pt,weight:"bold")
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  c
 }))
 show figure:set block(above:leading,below:leading)
 set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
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
  block(width:100%,sticky:true,above:leading,below:leading,text(weight:"bold")[【参考文献】])
  let entries=slots.at("bib_entries",default:())
  let overrides=get("reference_text").split("\n").map(x=>x.split("｜")).filter(v=>v.len()==2 and v.first()!="" and v.last()!="")
  if entries.len()>0 and overrides.len()>0{
   let manual=slots.at("bib_manual",default:none)
   render-bib(manual,size:12pt,leading:leading,entry-spacing:leading)
   let items=entries.map(e=>{let o=overrides.find(v=>v.first()==e.key);if o!=none{e.insert("body",text(o.last()));if e.label==none{e.insert("label",[\[#e.index\]])}};e})
   render-bib(oni-bib-default(mode:"hanging",entries:items,leading:leading,entry-spacing:leading),size:12pt,hanging-indent:2em)
  }else{render-bib(slots.at("bibliography",default:[]),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:2em)}
 }
 if has("abstract-en") or get("title_en") not in ("",none){
  if get("title_en") not in ("",none){linefield(get("title_en"),face:latin-serif,weight:"bold",where:center)}
  if authors.any(a=>a.at("name_en",default:"") not in ("",none)){
   let ea=authors.filter(a=>a.at("name_en",default:"") not in ("",none))
   let eu(a)=a.affiliation_list.map(u=>u.at("name_en",default:"")).filter(n=>n not in ("",none)).dedup()
   let all=ea.map(eu).flatten().dedup()
   if all.len()<=1{linefield([#if all.len()==1{[#all.first()　]}#ea.map(a=>a.name_en).join("; ")],face:latin-serif,where:center)}
   else{
    linefield(all.enumerate().map(((i,u))=>[#(i+1). #u]).join([; ]),face:latin-serif,where:center,gap:3pt)
    linefield(ea.map(a=>{let ix=eu(a).map(u=>str(all.position(v=>v==u)+1));[#a.name_en#if ix.len()>0{super(ix.join(","))}]}).join([; ]),face:latin-serif,where:center,gap:3pt)
   }
  }
  if has("abstract-en"){linefield([#strong[Abstract:] #slots.at("abstract-en")],face:latin-serif)}
  if meta.keywords_en_list.len()>0{linefield([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
 }
}
