#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let authors=if meta.is_blind{()}else{meta.authors}
 let song=zh-serif
 let af(a)=a.affiliation_list.map(u=>u.name).filter(n=>n not in ("",none)).dedup()
 let size=9.75pt
 let leading=6pt
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(width:216mm,height:291mm,margin:(x:25mm,top:33mm,bottom:24mm),header:align(center,text(font:zh-sans,size:9.75pt)[农村经济]),footer:context align(center,counter(page).display("1")),numbering:none)
 set text(font:song,size:size,top-edge:size,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
 let linefield(x,fs:size,where:left,weight:"regular",face:song,gap:leading)=if x not in (none,"",[],[ ]){
  block(width:100%,above:gap,below:gap,align(where,{
   set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:where==left)
   x
  }))
 }

 let roles=get("author_roles").split("\n").map(l=>l.split("｜"))
 linefield([#meta.title#if not meta.is_blind and get("funding")!=""{super("*")}],fs:20.5pt,weight:"bold",where:center,face:zh-strong,gap:9pt)
 if authors.len()>0{linefield(authors.map(a=>a.name).join("　"),fs:13pt,where:center,face:zh-kai,gap:8pt)}
 if has("abstract"){linefield([#strong[［摘要］]#slots.abstract],face:zh-kai,gap:3pt)}
 if meta.keywords_list.len()>0{linefield([#strong[［关键词］]#meta.keywords_list.join("；")],face:zh-kai,gap:3pt)}
 if get("classification")!="" or get("document_code")!="" or get("article_number")!=""{
  linefield([#if get("classification")!=""{[［中图分类号］#get("classification")]}#if get("document_code")!=""{[　［文献标识码］#get("document_code")]}#if get("article_number")!=""{[　［文章编号］#get("article_number")]}],face:zh-kai,gap:3pt)
 }
 if authors.len()>0{
  let rows=authors.map(a=>{
   let r=roles.find(x=>x.len()>1 and x.first()==a.name)
   [#a.name#if r!=none{[，#r.slice(1).join("｜")]}#if af(a).len()>0{[，#af(a).join("；")]}]
  })
  block(width:100%,above:4pt,below:8pt,text(size:9.75pt,font:zh-kai,grid(columns:(4em,1fr),align:left+top,[［作者］],rows.map(r=>block(width:100%,r)).join())))
 }
 if not meta.is_blind and (get("funding")!="" or get("corresponding_bio")!=""){
  place(bottom,float:true,clearance:10pt,block(width:100%,{
   line(length:35%,stroke:.5pt)
   if get("funding")!=""{linefield([\* 基金项目：#get("funding")],fs:8pt,gap:2pt)}
   if get("corresponding_bio")!=""{linefield(get("corresponding_bio"),fs:8pt,gap:2pt)}
  }))
 }
 set heading(numbering:(..n)=>{
  let d=n.pos()
  if d.len()==1{numbering("一、",d.last())}else if d.len()==2{numbering("（一）",d.last())}else if d.len()==3{numbering("1.",d.last())}else{numbering("（1）",d.last())}
 })
 show heading:x=>block(width:100%,sticky:true,above:leading,below:leading,{
  set par(first-line-indent:0pt)
  align(left,text(font:zh-strong,size:size,weight:"bold",x))
 })
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:10pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:9.75pt,top-edge:9.75pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
 set figure(numbering:"1",gap:6pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):set block(width:100%)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):f=>{
  set figure.caption(position:top)
  show block:set block(breakable:true)
  block(width:100%,breakable:true,f)
 }
 set figure.caption(separator:h(.6em))
 show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,{
  set text(size:9.75pt,weight:"bold")
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  c
 }))
 show figure:set block(above:leading,below:leading)
 set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
 set math.equation(numbering:"(1)")
 show math.equation.where(block:true):set block(above:leading,below:leading)

 let entries=slots.at("bib_entries",default:())
 let target(c)={
  if c.func()==link and entries.any(e=>e.target!=none and c.dest==label(e.target)){entries.find(e=>e.target!=none and c.dest==label(e.target)).target}
  else if c.func()==[].func(){c.children.map(target).find(x=>x!=none)}
  else if c.func() in (strong,emph,link){target(c.body)}
  else{none}
 }
 let citation-only(c)={
  if c.func()==link{target(c)!=none}
  else if c.func()==[].func(){c.children.all(citation-only)}
  else if c.func() in (strong,emph){citation-only(c.body)}
  else if c.func()==text{c.text.match(regex("^[\\s\\[\\]［］()（），,；;。.]*$"))!=none}
  else if c.func()==space{true}
  else{false}
 }
 let manualrefs=get("reference_note_ordinals").split("\n").map(x=>x.split("｜")).filter(x=>x.len()>1)
 let overrides=get("reference_text").split("\n").map(x=>x.split("｜")).filter(v=>v.len()==2 and v.first()!="" and v.last()!="")
 let mark(f)={
  counter("rural-allnote").step()
  context{
   let ordinal=counter("rural-allnote").get().first()
   let dest=target(f.body)
   let line=manualrefs.find(x=>x.first()==str(ordinal))
   let linked=if dest!=none and citation-only(f.body){(dest,)}else if line!=none and line.slice(1).all(k=>entries.any(e=>e.key==k and e.target!=none)){line.slice(1).map(k=>entries.find(e=>e.key==k).target)}else{()}
   if linked.len()>0{
    for d in linked{
     counter("rural-cit").step()
     context{
      let n=counter("rural-cit").get().first()
      super(link(label("rural-cit-"+str(n)),[［#n］]))
      [#metadata((n:n,dest:d,body:f.body)) <rural-cit>]
     }
    }
   }else{f}
  }
 }
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (quote,strong,emph,link,list.item,enum.item){has-note(c.body)}
    else{false}
  }
  let render-endnotes(c)={
    if c.func()==footnote{mark(c)}
    else if c.func()==[].func(){c.children.map(render-endnotes).join()}
    else if not has-note(c){c}
    else if c.func()==quote{quote(block:c.block,render-endnotes(c.body))}
    else if c.func()==strong{strong(render-endnotes(c.body))}
    else if c.func()==emph{emph(render-endnotes(c.body))}
    else if c.func()==link{link(c.dest,render-endnotes(c.body))}
    else if c.func()==list.item{list.item(render-endnotes(c.body))}
    else if c.func()==enum.item{if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}else{enum.item(c.number,render-endnotes(c.body))}}
    else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else{c}
  }

 render-endnotes(slots.at("body",default:[]))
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
        render-endnotes(appendix-content)
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
 if not meta.is_blind and has("acknowledgements"){linefield([致谢：#slots.acknowledgements])}
 context{
  let all=query(<rural-cit>).map(x=>x.value)
  let hand=slots.at("bib_manual", default: [])
  if all.len()>0 or hand not in ([],[ ]) or entries.len()>0{
   linefield([参考文献：],weight:"bold",fs:9.75pt,where:left,gap:5pt)
   let seen=()
   for occ in all{
    let matching=if occ.dest==none{(occ,)}else{all.filter(x=>x.dest==occ.dest)}
    if occ.dest==none or occ.dest not in seen{
     if occ.dest!=none{seen.push(occ.dest)}
     let e=entries.find(e=>e.target==occ.dest)
     let o=overrides.find(x=>x.first()==(if e==none{str(occ.n)}else{e.key}))
     let b=if o!=none{o.last()}else if e!=none{e.body}else{occ.body}
     block(width:100%,above:3pt,below:3pt,{
      set text(size:8.5pt,font:zh-kai)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      for q in matching{[#metadata(none)#label("rural-cit-"+str(q.n))]}
      if e!=none{[#metadata(none)#label(e.target)]}
      [#matching.map(q=>[［#q.n］]).join()#b]
     })
    }
   }
   for e in entries.filter(e=>e.target not in seen){
    let o=overrides.find(x=>x.first()==e.key)
    block(width:100%,text(size:8.5pt,font:zh-kai,[#if e.target!=none{[#metadata(none)#label(e.target)]}#if o!=none{o.last()}else{e.body}]))
   }
   render-bib(hand,size:8.5pt,leading:5pt,entry-spacing:5pt)
  }
 }
 if get("title_en")!=""{linefield(get("title_en"),face:latin-serif,weight:"bold",fs:12pt,where:center,gap:7pt)}
 if authors.any(a=>a.at("name_en",default:"")!=""){linefield(authors.map(a=>a.at("name_en",default:"")).filter(x=>x!="").join("　"),face:latin-serif,where:center,gap:3pt)}
 if has("abstract-en"){linefield([#strong[Abstract:] #slots.at("abstract-en")],face:latin-serif,fs:9pt,gap:3pt)}
 if meta.keywords_en_list.len()>0{linefield([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:9pt,gap:3pt)}
}
