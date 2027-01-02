#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and (title==none or a!=number-text(title))).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-academic-defaults
  show: oni-figures.with(layout:alt-layout)
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])


  let mode=get("document_mode",default:"manuscript")
  let energy=get("target_journal",default:"materials")=="energy"
  let research=get("article_type",default:"research")=="research" and not energy
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let unit(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(a)=a.at("affiliation_list",default:()).map(unit).filter(x=>x!="").dedup()
  let all-units=authors.map(units).flatten().dedup()
  let part(k,h,allow:true)=if allow and has(k){heading(numbering:none,outlined:false,h);slot(k);parbreak()}
  let field(k,h)=if get(k,default:"")!=""{[#strong(h) #get(k)];parbreak()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:7pt) if energy and mode!="graphical-abstract"
  show selector(figure).or(raw,footnote.entry):set par.line(numbering:none) if energy
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:20pt,below:10pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  set table(align:(x,y)=>if x==0{left+top}else{right+top},inset:4pt,stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none})
  show table.cell:set par(leading:8.7pt,spacing:5pt)
  let title()={
    if meta.title!=""{block(width:100%,below:15.6pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}]).join(", "))
      for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))+authors.filter(a=>a.at("email",default:"")!="")
      if contacts.len()>0{
        let a=contacts.first()
        [Correspondence: #a.name #if a.at("email",default:"")!="" {link("mailto:"+a.email,a.email)}]
        parbreak()
      }
      field("correspondence_address",[Correspondence address:])
    }
    field("running_head",[Running head:])
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
  }
  let abstract-parts=(("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
  let abstract()={
    if has("abstract") or abstract-parts.any(p=>has(p.first())){
      heading(numbering:none,outlined:false)[Abstract]
      if energy{
        (("abstract",)+abstract-parts.map(p=>p.first())).filter(has).map(slot).join([ ])
        parbreak()
      }else{
        if has("abstract"){slot("abstract");parbreak()}
        for (k,h) in abstract-parts{
          if has(k){
            if research{[#strong(h): #slot(k)];parbreak()}
            else{slot(k);parbreak()}
          }
        }
      }
    }
  }
  let appendix()=if has("appendix"){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let nodes=slot("appendix").at("children",default:(slot("appendix"),))
    if not nodes.any(n=>n.func()==heading and n.depth==1){heading(numbering:none)[Appendix A]}
    {
      show heading.where(level:1):h=>context{
        block(width:100%,sticky:true,above:15pt,below:8pt,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()): #h.body]))
      }
      slot("appendix")
    }
  }
  let manuscript()={
    abstract()
    part("lay-summary","Lay Summary")
    slot("body");slot("figures");slot("tables")
    appendix()
    part("acknowledgements","Acknowledgements",allow:named)
    part("funding","Study funding",allow:named)
    part("apc-funding","APC funding",allow:named)
    if named and (has("author-contributions") or has("credit")){
      heading(numbering:none,outlined:false)[Author contributions]
      slot("author-contributions");slot("credit")
      parbreak()
    }
    part(if named{"ai-declaration"}else{"ai-declaration-blind"},"AI declaration")
    let data-key=if named{"data-availability"}else{"data-availability-blind"}
    if energy and not has(data-key){heading(numbering:none,outlined:false)[Data availability]}
    else{part(data-key,"Data availability")}
    part(if named{"competing-interests"}else{"competing-interests-blind"},"Competing interests")
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slot("bibliography"),size:12pt,leading:8.7pt,entry-spacing:6pt)}else{slot("bib_manual")}
    }
  }
  let support()={
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    part("supporting-information","Supplementary material")
  }
  let capture-art(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let data=if p==none {(body:f.body,title:none,note:none,translated:none,footnotes:[])} else {
        (body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)
      }
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,..data))<ooms-art>])
      if not source-only and f.kind==image{
        block(width:100%,text(style:"italic",[#f.supplement #n: Artwork supplied separately; the legend is at the end of the manuscript.]))
      }else if not source-only{block(width:100%,text(style:"italic",[#f.supplement #n appears at the end of the manuscript.]))}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<ooms-art>#if not source-only{[Unnumbered table appears at the end of the manuscript.] }])}
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[]))<ooms-art>#if not source-only{[Figure artwork is supplied separately.] }])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ooms-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<ooms-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#if k==image{[Figure]}else{x.supplement} #x.n.] #if x.title!=none{x.title}]}
      if not legends and i > 0 and k==image{pagebreak(weak:true)}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
        x.body
      }else{
        if not legends{if x.n!=none{block(width:100%,align(center,[Figure #x.n]))};align(center,x.body)}
        if not images-only{if cap!=none{block(width:100%,cap)};alt-line(meaningful-alt(x.body,x.title))}
      }
      if not images-only{
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        x.footnotes
      }
    }
  }

  set footnote.entry(separator:none) if mode=="figures-file"
  show footnote.entry:e=>context{if not query(<ooms-hidden-note>).any(m=>m.value==e.note.location()){e}}
  if mode=="figures-file"{
    capture-art({for k in ("abstract","abstract-objectives","abstract-methods","abstract-results","abstract-conclusions","body","figures","tables","appendix"){slot(k)}},source-only:true)
    deferred(image,images-only:true)
  }else if mode=="graphical-abstract"{
    set page(width:127.5mm,height:51mm,margin:0pt,numbering:none)
    set image(width:127.5mm,height:51mm,fit:"contain")
    show figure:f=>f.body
    align(center+horizon,slot("graphical-abstract"))
  }else if mode=="cover-letter"{title();part("cover-letter","Cover letter",allow:named)}
  else if mode=="title-page"{title()}
  else if mode=="supplement"{
    title()
    support()
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slot("bibliography"),size:12pt,leading:8.7pt,entry-spacing:6pt)}else{slot("bib_manual")}
    }
  }
  else{
    title()
    if mode=="review-copy"{
      manuscript()
      support()
      part("graphical-abstract","Graphical abstract")
      part("cover-letter","Cover letter",allow:named)
    }
    else{
      capture-art(manuscript())
      deferred(table)
      deferred(image,legends:true)
      if has("supporting-information"){block[Supplementary material is supplied separately.]}
      if has("graphical-abstract"){block[Graphical abstract is supplied separately.]}
      if named and has("cover-letter"){block[Cover letter is supplied separately.]}
    }
  }
}
