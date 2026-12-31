#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("export_part",d:"complete")
  let leading=8.7pt
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:leading,spacing:leading,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set block(width:100%,above:leading+8pt,below:leading+2pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:leading,first-line-indent:0pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:4pt))
  show table.cell:set par(leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  let section(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,above:0pt,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))
  let identity()=if named{
    let orgs=au.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)).flatten().dedup()
    block(width:100%,sticky:true,au.map(a=>{
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
      let ids=units.map(u=>numbering("a",orgs.position(v=>v==u)+1)).join(",")
      [#a.name#if has(ids){super(ids)}#if a.at("corresponding",default:false){super("*")}]
    }).join(", "))
    for (i,u) in orgs.enumerate(){block(width:100%)[#super(numbering("a",i+1)) #u]}
    for a in au.filter(a=>a.at("corresponding",default:false)){
      block(width:100%,above:6pt)[*Corresponding author:* #a.name#if has(a.at("email",default:"")){[, #a.email]}]
    }
    if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
  }
  let part(label,k)=if has(s(k)){heading(label);s(k);parbreak()}
  let abstract-block()={
    section([Abstract],"abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:5pt)[*Keywords:* #meta.keywords_list.join(", ")]}
  }
  let conflicting()={
    let safe=if named{s("competing-interests")}else{s("competing-interests-blind")}
    if has(safe){heading(numbering:none,[Declaration of competing interest]);safe}
    else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none,[Declaration of competing interest]);[The authors declare no competing interests.]}
  }
  let refs()=if has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
    heading(numbering:none,[References])
    s("bib_manual")
    oni-bib-default(entries:slots.at("bib_entries",default:()),mode:"grid",leading:leading,entry-spacing:leading)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{numbering("A",n.pos().first())}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,above:leading+8pt,below:leading,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
    }
    let n(k)=[#numbering("A",calc.max(1,counter(heading).get().first())).#k]
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:k=>[(#n(k))])
    s("appendix")
  }
  let narrative()={
    section([Abbreviations],"abbreviations")
    part([Introduction],"introduction")
    part([Materials and methods],"methods")
    part([Theory/calculation],"theory")
    s("body")
    part([Results],"results")
    part([Discussion],"discussion")
    part([Conclusions],"conclusions")
    s("tables")
    s("figures")
    appendix()
  }
  let content()={abstract-block();narrative()}
  let record(f)=context{
    if f.kind in (image,table){
      let p=oni-parts(f)
      if p!=none{
        pdf.artifact([#metadata((kind:f.kind,number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<separate-object>])
      }
    }else{f}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,footnotes:none))<separate-object>])
  let collect()={
    show figure:record
    show table:record-table
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
    show selector(list).or(enum).or(parbreak).or(line).or(rect):none
    pdf.artifact(content())
  }
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  show footnote.entry:e=>context if mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legends:false)=context{
    let objects=query(<separate-object>).map(x=>x.value).filter(p=>p.kind==kind)
    for (i,p) in objects.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      let cap=if p.number!=none or p.title!=none{[#p.number#if p.number!=none and p.title!=none{[. ]}#p.title]}else{none}
      if legends{if cap!=none{block(width:100%,above:6pt,below:6pt,cap)}}
      else if p.kind==table{
        if cap!=none{block(width:100%,sticky:true,below:7pt,cap)}
        p.body
      }else{figure(p.body,kind:image,numbering:none,supplement:[],caption:cap,outlined:false)}
      if p.translated!=none{parbreak();p.translated}
      if p.note!=none{parbreak();p.note}
      if not legends and p.footnotes!=none{p.footnotes}
    }
  }
  let deferred(f)=context{
    if f.kind in (image,table) and f.kind==image {
      let p=oni-parts(f)
      if p!=none{
        block(width:100%,above:6pt,below:6pt,[#if p.number!=none{p.number}else{[Illustration]} is included in Separate #if f.kind==table{[tables]}else{[figures]}.])
        record(f)
      }
    }else{f}
  }

  let private()=if named{
    section([Acknowledgements],"acknowledgements")
    section([Funding],"funding")
    section([CRediT authorship contribution statement],"author-contributions")
  }
  if mode=="title"{
    title()
    identity()
    private()
    conflicting()
  }else if mode in ("figures","legends","tables"){
    title()
    heading(numbering:none,if mode=="tables"{[Tables]}else if mode=="legends"{[Figure captions]}else{[Figures]})
    collect()
    replay(if mode=="tables"{table}else{image},legends:mode=="legends")
    if mode=="legends"{s("figure-legends")}
  }else if mode=="supplement"{
    title()
    section([Supplementary material],"supplementary")
    if has(s("supplementary")){refs()}
  }else if mode=="reviewers"{
    title()
    if named{section([Suggested referees],"reviewer-suggestions")}
  }else{
    title()
    identity()
    if mode=="main"{
      show figure:deferred
      content()
    }else{content()}
    if mode=="complete"{private();conflicting()}
    else{
      if named and ("acknowledgements","funding","author-contributions","competing-interests").any(k=>has(s(k))){
        block(width:100%,above:8pt,[Author-identifying declarations are in Separate title page.])
      }
      if not named{conflicting()}
    }
    section([Declaration of generative AI use],"ai-declaration")
    section([Data availability],"data-availability")
    refs()
    if mode=="main"{context if query(<separate-object>).any(x=>x.value.kind==image){heading(numbering:none,[Figure captions]);replay(image,legends:true)}}
    section([Additional figure captions],"figure-legends")
    if has(s("supplementary")){block(width:100%,above:8pt,[Supplementary material is included in its separate export.])}
    if named and has(s("reviewer-suggestions")){block(width:100%,above:8pt,[Referee suggestions are included in the Suggested referees export.])}
  }
}
