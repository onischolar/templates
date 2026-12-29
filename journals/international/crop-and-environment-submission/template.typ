#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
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
  set heading(numbering:"1.1")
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
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>a.at("email",default:"")!="").slice(0,calc.min(1,authors.filter(a=>a.at("email",default:"")!="").len()))}
      for a in contacts.slice(0,calc.min(1,contacts.len())){[Correspondence: #a.name #if a.at("email",default:"")!=""{link("mailto:"+a.email,a.email)}];parbreak()}
      for a in authors.filter(a=>a not in contacts and a.at("email",default:"")!=""){[#a.name: #link("mailto:"+a.email,a.email)];parbreak()}
      field("correspondence_address",[Correspondence address:])
      field("equal_contribution",[Equal contribution:])
      part("ethics-approval","Ethics approval statement")
      part("permission-to-reproduce","Permission to reproduce material")
    }

  }
  let required(k,h,private-key:true)={
    heading(numbering:none,outlined:false,h)
    let chosen=if not named and private-key{k+"-blind"}else{k}
    if has(chosen){slot(chosen);parbreak()}
  }
  let appendix()=if has("appendix"){
    set heading(numbering:"A.1",supplement:[Appendix])
    counter(heading).update(0)
    show heading.where(level:1): h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first())#if h.body!=[Appendix]{[. #h.body]}])}
    }
    let ap-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:ap-number)
    set math.equation(numbering:n=>[(#ap-number(n))])
    let content=slot("appendix")
    if not content.fields().at("children",default:(content,)).any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))){heading[Appendix]}
    content
  }
  let refs()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(slot("bibliography"),size:12pt,leading:8.7pt,entry-spacing:6pt)}else{slot("bib_manual")}
  }
  let manuscript()={
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
    slot("body");slot("figures");slot("tables")
    appendix()
    required("conflicts-of-interest",[Conflicts of interest])
    required("funding",[Funding])
    part("author-contributions","Author contributions",allow:named)
    required("data-availability",[Data availability])
    part("acknowledgements","Acknowledgments",allow:named)
    refs()
  }
  let support()={
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    part("supporting-information","Supplementary material")
  }
  let capture-art(content,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if inline and f.kind==table{f;return}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<crop-env-art>])
      if inline and f.kind==image{block(width:100%,align(center,p.body));block(width:100%,align(center,[Figure #n]))}
      else if not source-only and f.kind==image{
        block(width:100%,[#strong[#f.supplement #n.] #p.title])
        if f.kind==image{alt-line(meaningful-alt(p.body,p.title))}
        if p.note!=none{p.note}
        if p.translated!=none{p.translated}
        block(width:100%,text(style:"italic",[#f.supplement #n is supplied separately.]))
      }else if not source-only{block(width:100%,text(style:"italic",[#f.supplement #n appears at the end of the manuscript.]))}
    }
    show table:t=>if inline{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<crop-env-art>#if not source-only{[Unnumbered table appears at the end of the manuscript.] }])}
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[]))<crop-env-art>#if not source-only{[Figure artwork is supplied separately.] }])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<crop-env-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<crop-env-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#if k==image{[Fig.]}else{x.supplement} #x.n.] #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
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
  show footnote.entry:e=>context{if not query(<crop-env-hidden-note>).any(m=>m.value==e.note.location()){e}}
  if mode=="figures-file"{
    capture-art({for k in ("abstract","body","figures","tables"){slot(k)};appendix()},source-only:true)
    deferred(image,images-only:true)
  }else if mode=="cover-letter"{title();part("cover-letter","Cover letter",allow:named)}
  else if mode=="title-page"{title()}
  else if mode=="supplement"{title();support();refs()}
  else{
    title()
    manuscript()
    if mode=="review-copy"{if has("supporting-information"){pagebreak(weak:true);support()};part("cover-letter","Cover letter",allow:named)}
    else {
      if has("supporting-information"){block[Supplementary material is supplied separately.]}
      if named and has("cover-letter"){block[The cover letter is supplied separately.]}
    }
  }
}
