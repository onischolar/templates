#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none, "", [], [ ], ())
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let sec(k,label,level:1)=if has(s(k)){heading(level:level,numbering:none,label);s(k);parbreak()}
  let field(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let units(x)=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let allunits=a.map(units).flatten().dedup()
  let mark(x)=units(x).map(u=>numbering("a",allunits.position(v=>v==u)+1)).join(",")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set par(first-line-indent:0pt,leading:8pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt)
  let title()=if has(meta.title){block(width:100%,above:8pt,below:12pt,align(center,strong(meta.title)))}
  let identities()=if named{
    if a.len()>0{
      block(width:100%,a.map(x=>[#x.name#if has(mark(x)){super(mark(x))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("present_address",default:"")) or has(x.at("note",default:"")){footnote([#if has(x.at("present_address",default:"")){[Present address: #x.present_address]} #if has(x.at("note",default:"")){x.note}])}]).join([, ]))
      for (i,u) in allunits.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      for x in a{
        if has(x.at("email",default:"")) or x.at("corresponding",default:false){field(if x.at("corresponding",default:false){[Correspondence]}else{[Email]},[#x.name#if has(x.at("email",default:"")){[, #x.email]}])}
        if has(x.at("address",default:"")) and not (x.address in units(x)){field([#x.name],x.address)}
      }
    }
    field([Correspondence address],g("correspondence_address"))
    field([Word count],g("word_count"))
    sec("contact-details",[Contact details])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let abstract()={
    if has(s("abstract")) or has(g("trial_registration")){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      field([Trial registration],g("trial_registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  }
  let append()=if has(s("appendix")){
    let material=s("appendix")
    let chunks=if material.has("children"){material.children}else{(material,)}
    let cuts=range(chunks.len()).filter(i=>chunks.at(i).func()==heading and chunks.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:chunks.len())}else{chunks.len()}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#letter.#n)])
        set heading(numbering:none)
        show heading.where(level:1): h=>block(width:100%,above:10pt,below:6pt,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{block(width:100%,above:10pt,below:6pt,strong([Appendix #letter]))}
        chunks.slice(start,end).join()
      }
    }
  }
  let supplemental()={set figure(numbering:"S1");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);sec("supplementary",[Supplementary material]);sec("supplementary-caption",[Supplementary file captions])}
  let capture(body,only:false,main:false)={
    show figure.where(kind:image): f=>context {
      let p=oni-parts(f)
      let d=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:d.body,title:d.title,note:d.note,translated:d.translated,footnotes:d.footnotes,supplement:f.supplement))<artwork>])
      if main{block(width:100%,[#f.supplement #if n!=none{n} is supplied separately.])}
    }
    if only{
      set heading(bookmarked:false,outlined:false)
      show table:none
      show figure.where(kind:table):none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<hiddennote>])}
      pdf.artifact(body)
    }else{body}
  }
  show footnote.entry:e=>context {if not query(<hiddennote>).any(m=>m.value==e.note.location()){e}}
  let figures(legends:false)=context{
    for (i,x) in query(<artwork>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{align(center,x.body)}
      if x.n!=none or x.title!=none{block(width:100%,above:5pt,[#x.supplement #if x.n!=none{x.n}. #if x.title!=none{x.title}])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  
  let declarations()=if named{
    sec("acknowledgements",[Acknowledgments])
    sec("author-contributions",[Author Contributions])
    heading(numbering:none)[Statements and Declarations]
    for (k,label) in (("ethics",[Ethical considerations]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("conflicts",[Declaration of conflicting interest]),("funding",[Funding]),("data-availability",[Data availability])){
      heading(level:2,numbering:none,label)
      if has(s(k)){s(k)}
      parbreak()
    }
  }
  let body()={
    s("body")
    sec(if named{"methods-ethics"}else{"methods-ethics-blind"},[Ethical approval],level:2)
    sec("methods-consent",[Informed consent],level:2)
    sec("ai-disclosure",[AI disclosure])
    s("tables");s("figures")
  }
  if mode=="title"{title();identities();declarations()}
  else if mode=="cover"{title();if named{identities();sec("cover-letter",[Cover letter])}}
  else if mode=="checklist"{title();sec("reporting-checklist",[Reporting checklist])}
  else if mode=="supplement"{title();append();supplemental();refs()}
  else if mode in ("figures","captions"){
    set footnote.entry(separator:none)
    capture({s("body");s("tables");s("figures")},only:true)
    figures(legends:mode=="captions")
    if mode=="captions"{sec("figure-legends",[Additional figure captions])}
  }else{
    title()
    abstract()
    if has(s("body")){pagebreak(weak:true)}
    if named{identities()}
    body()
    if mode=="complete" and named{declarations()}
    refs()
    sec("figure-legends",[Additional figure captions])
    if mode=="complete"{append();supplemental();sec("reporting-checklist",[Reporting checklist]);if named{sec("cover-letter",[Cover letter])}}
    else if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-caption")){[Supplemental material is supplied separately.]}
    if mode=="main" and named and ("acknowledgements","author-contributions","ethics","consent","consent-publication","conflicts","funding","data-availability").any(k=>has(s(k))){block([Statements and declarations are included on the separate title page.])}
  }

}
