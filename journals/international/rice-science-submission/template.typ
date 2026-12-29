#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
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
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:7pt) if get("line_numbers",default:true) and mode in ("manuscript","review-copy","final-manuscript")
  show selector(raw).or(footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:20pt,below:10pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption.where(position:bottom):set text(size:8pt,weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none})
  show table.cell:set par(leading:5pt,spacing:4pt,justify:false)
  let author-name(a)={let words=a.name.split(" ");if words.len() < 2 or words.any(w=>w==upper(w) or w.match(regex("[\\p{Han}]"))!=none){a.name}else{(words.slice(0,-1)+(upper(words.last()),)).join(" ")}}
  let title()={
    if meta.title!=""{block(width:100%,below:15.6pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[#author-name(a)#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if a.at("note",default:"")!=""{footnote(a.note)}#if a.at("present_address",default:"")!=""{footnote(a.present_address)}]).join(", "))
      for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0{contacts=authors.filter(a=>a.at("email",default:"")!="").slice(0,calc.min(1,authors.filter(a=>a.at("email",default:"")!="").len()))}
      for a in contacts.slice(0,calc.min(1,contacts.len())){[Correspondence: #a.name #if a.at("email",default:"")!=""{link("mailto:"+a.email,a.email)}];parbreak()}
      field("correspondence_address",[Correspondence address:])
    }
    if named{field("telephone",[Telephone:])}
    field("running_title",[Running title:])
  }
  let nodes(c)=c.fields().at("children",default:(c,))
  let is-top-heading(h)=h.func()==heading and (h.at("level",default:auto)==1 or (h.at("level",default:auto)==auto and h.at("depth",default:1)==1))
  let fields=(("introduction","INTRODUCTION"),("results","RESULTS"),("discussion","DISCUSSION"),("conclusion","CONCLUSIONS"),("methods","METHODS"))
  let body-part(k, title) = if has(k) {
      let content = slot(k)
      if not nodes(content).any(is-top-heading) {
        heading(numbering:none,title)
      }
      content
      parbreak()
  }
  let body-keys(h)=if is-top-heading(h){
    let title=lower(h.body.at("text",default:""))
    if title in ("materials and methods","materials & methods","methods","methodology","experimental","experimental methods"){("methods",)}
    else if title in ("results and discussion","results & discussion"){("results","discussion")}
    else if title in ("conclusion","conclusions"){("conclusion",)}
    else if title in fields.map(f=>f.first()){(title,)}else{()}
  }else{()}
  let body-content()={
    let content=if has("body"){nodes(slot("body"))}else{()}
    let keys=fields.map(f=>f.first())
    let seen=content.map(body-keys).flatten()
    let cursor=if seen.len()==0{1}else{0}
    let missing(start,stop)=for pair in fields.slice(start,stop){if pair.first() not in seen{body-part(..pair)}}
    missing(0,cursor)
    let merged=()
    for n in content{
      let matched=body-keys(n)
      if matched.len()>0{
        let stop=keys.position(k=>k==matched.first())
        if stop>=cursor{missing(cursor,stop);cursor=keys.position(k=>k==matched.last())+1}
      }
      n
      for k in matched.filter(k=>k not in merged){if has(k){parbreak();nodes(slot(k)).filter(h=>not (body-keys(h)==(k,) and not h.has("label"))).join();parbreak()}}
      merged+=matched
    }
    if content.len()>0{parbreak()}
    missing(cursor,fields.len())
  }
  let manuscript()={
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[*Key words:* #meta.keywords_list.join("; ")];parbreak()}
    body-content()
    let dk=if named{"data-availability"}else{"data-availability-blind"}
    if has(dk){heading(level:2,numbering:none)[Data availability];slot(dk);parbreak()}
    slot("figures");slot("tables")
    part(if named{"competing-interests"}else{"competing-interests-blind"},"DECLARATION OF INTERESTS")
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
    part("appendix","Appendix");part("supporting-information","Supplementary material")
  }
  let capture-art(content,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      if p==none{if not source-only{f};return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if inline and f.kind==table{f;return}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<rice-art>])
      if not source-only{block(width:100%,text(size:8pt,weight:"bold",[#f.supplement #n. #p.title]));if p.note!=none{text(size:8pt,weight:"bold",p.note)};block(width:100%,text(style:"italic",[Figure supplied separately.]))}
    }
    show table:t=>if inline{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<rice-art>#if not source-only{[Unnumbered table supplied separately.] }])}
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[]))<rice-art>#if not source-only{[Figure artwork supplied separately.] }])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rice-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<rice-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#if k==image{[Fig.]}else{x.supplement} #x.n.] #if x.title!=none{x.title}]}
      if not legends{pagebreak(weak:true)}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
        x.body
      }else{
        if not legends{align(center,x.body)}
        if not images-only{if cap!=none{block(width:100%,cap)}}
      }
      if not images-only{
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        x.footnotes
      }
    }
  }

  set footnote.entry(separator:none) if mode=="figures-file"
  show footnote.entry:e=>context{if not query(<rice-hidden-note>).any(m=>m.value==e.note.location()){e}}
  if mode=="figures-file"{
    capture-art({for k in ("abstract","introduction","results","body","discussion","conclusion","methods","figures","tables"){slot(k)}},source-only:true)
    deferred(image,images-only:true)
  }else if mode=="cover-letter"{title();part("cover-letter","Cover letter",allow:named);part("cover-significance","Significance and compliance",allow:named);part("competing-interests","Declaration of interests",allow:named);part("review-response","Response to reviewers",allow:named)}
  else if mode=="title-page"{title();if named{part("dedication","Dedication");part("acknowledgements","Acknowledgements");part("funding","Funding")}}
  else if mode=="supplement"{title();support();if has("bibliography"){heading(numbering:none)[References];render-bib(slot("bibliography"),size:12pt,leading:8.7pt,entry-spacing:6pt)}}
  else{
    title()
    if mode=="review-copy"{
      if named{part("dedication","Dedication");part("acknowledgements","Acknowledgements");part("funding","Funding")}
      manuscript();support();part("cover-letter","Cover letter",allow:named);part("cover-significance","Significance and compliance",allow:named);part("review-response","Response to reviewers",allow:named)
    }else{
      if mode=="final-manuscript"{capture-art(manuscript(),inline:true)}else{manuscript()}
      if named and (has("dedication") or has("acknowledgements") or has("funding")){block[Dedications, acknowledgements and funding are supplied on the separate title page.]}
      if has("appendix") or has("supporting-information"){block[Supplemental data are supplied separately.]}
    }
  }
}
