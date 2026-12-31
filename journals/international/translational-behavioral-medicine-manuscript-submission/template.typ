#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"manuscript")
  let named=not meta.is_blind and mode in ("complete","title-page","cover","manuscript")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show quote.where(block:true):set par(leading:1.8pt,spacing:6pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  show footnote.entry:entry=>context {if not query(<inline-note>).any(m=>m.value==entry.note.location()) and (mode not in ("figures","tables") or not query(<source-footnote>).any(m=>m.value==entry.note.location())) {entry}}
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    block(width:100%,[#strong[#label:] #value])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let declarations()={
    field([Funding Sources],s("funding"))
    field([Involvement of the Funder],s("funder-role"))
    field([Conflicts of Interest],s("conflict-of-interest"))
    field([Human Rights],s("ethics"))
    field([Informed Consent],s("consent"))
    field([Consent for publication],s("consent-publication"))
    field([Welfare of Animals],s("animal-welfare"))
    if meta.at("article_type",default:"Original Research")!="Commentary/Position Paper" or ("study-registration","analytic-plan-registration","data-availability","code-availability","materials-availability").any(k=>has(s(k))){
      heading(numbering:none)[Transparency Statements]
      for (l,k) in (([Study registration],"study-registration"),([Analytic plan registration],"analytic-plan-registration"),([Availability of data],"data-availability"),([Availability of analytic code],"code-availability"),([Availability of materials],"materials-availability")){
        heading(level:2,numbering:none,l)
        if has(s(k)){s(k);parbreak()}
      }
    }
    field([Acknowledgments],s("acknowledgements"))
    field([Author contributions],s("author-contributions"))
    field([CRediT],s("credit"))
    field([AI disclosure],s("ai-disclosure"))
  }
  let titlepage(with-declarations:true)={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    let degrees=meta.at("author_degrees",default:"").split(";")
    for (i,a) in authors.enumerate() {
      [#a.name#if i < degrees.len() and has(degrees.at(i)){[, #degrees.at(i)]}]
      parbreak()
      for u in units(a){u;parbreak()}
      if has(a.at("email",default:"")){pair(if a.at("corresponding",default:false){[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")){pair([ORCID],a.orcid)}
    }
    if named {
      for (label,k) in (([Address],"correspondence_address"),([Telephone],"correspondence_phone"),([Present address],"present_address")) {pair(label,meta.at(k,default:""))}
      pair([Clinical Trials Registration],meta.at("trial_registration",default:""))
      for a in authors{if has(a.at("present_address",default:"")){pair([Present address],[#a.name — #a.present_address])}}
      pair([Keywords],meta.keywords_list.join("; "))
      pair([Article type],meta.at("article_type",default:"Original Research"))
      if with-declarations {declarations()}
    }
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let groups=(([Background],("abstract-background",)), ([Purpose],("abstract-objective",)), ([Methods],("abstract-design","abstract-methods")), ([Results],("abstract-results",)), ([Conclusions],("abstract-discussion","abstract-conclusions")))
    if has(s("abstract")) or groups.any(g=>g.at(1).any(k=>has(s(k)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,ks) in groups{
        let vals=ks.filter(k=>has(s(k))).map(s)
        if vals.len()>0{pair(label,vals.join([ ]))}
      }
    }
  }
  let body-part()={

    field([Introduction],s("introduction"))
    field([Conceptual framework],s("conceptual-framework"))
    field([Methods],s("methods"))
    field([Ethics approval],s("anonymous-ethics"),level:if has(s("methods")){2}else{1})
    field([Informed consent],s("anonymous-consent"),level:if has(s("methods")){2}else{1})
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Strengths and limitations],s("limitations"),level:if has(s("discussion")){2}else{1})
    field([Conclusions],s("conclusions"))

  }
  let supplement(include-appendix:true,include-extra:true)={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if include-appendix and has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
      parbreak()
    }
    if include-extra{field([Supplementary material],s("supplementary"));field([Supplementary references],s("supplementary-references"))}
  }
  let implications()={
    if ("implications","implications-research","implications-practice","implications-policy").any(k=>has(s(k))){
      heading(numbering:none)[Implications]
      if has(s("implications")){s("implications");parbreak()}
      pair([Research],s("implications-research"))
      pair([Practice],s("implications-practice"))
      pair([Policy],s("implications-policy"))
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=parts.enumerate().filter(((i,x))=>x.func()==heading and x.depth==1).map(((i,x))=>i)
    let starts=if cuts.len()==0{(0,)}else{cuts}
    if cuts.len()>0 and cuts.first()>0{parts.slice(0,cuts.first()).join()}
    for (i,from) in starts.enumerate(){
      let to=starts.at(i+1,default:parts.len())
      let letter=numbering("A",i+1)
      show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #h.body]))
      if parts.at(from).func()!=heading or parts.at(from).depth!=1{heading[Additional material]}
      parts.slice(from,to).join()
    }
  }
  if mode=="title-page"{titlepage()}
  else if mode=="coi-ethics"{
    if has(meta.title){strong(meta.title)}
    if not meta.is_blind{
      field([Conflict of interest],s("conflict-of-interest"))
      field([Adherence to ethical standards],s("coi-ethical-adherence"))
    }
  }
  else if mode=="graphical"{{show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};if named{field([Cover letter],s("cover-letter"))}}
  else if mode=="implications"{if has(meta.title){strong(meta.title)};implications()}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement(include-appendix:false);refs()}
  else{
    if named{titlepage(with-declarations:true);pagebreak(weak:true)}
    if has(meta.title){block(width:100%,strong(meta.title))}
    abstract-part()
    pair([Keywords],meta.keywords_list.join("; "))
    field([Lay summary],s("lay-summary"))
    field([Teaser text],s("teaser"))
    body-part()
    if has(s("tables")){s("tables")}
    if has(s("figures")){s("figures")}
    field([Figure legends],s("figure-legends"))
    if not named{field([AI disclosure],s("anonymous-ai-disclosure"))}
    refs()
    appendix()
    if mode=="complete"{
      if ("implications","implications-research","implications-practice","implications-policy").any(k=>has(s(k))){pagebreak(weak:true);implications()}
      if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supplement(include-appendix:false)}
      if has(s("graphical-abstract")){pagebreak(weak:true);field([Graphical abstract],s("graphical-abstract"))}
      if named{field([Adherence to ethical standards],s("coi-ethical-adherence"));field([Cover letter],s("cover-letter"))}
    }else{
      if ("implications","implications-research","implications-practice","implications-policy").any(k=>has(s(k))){block([Implications are provided in a separate submission file.])}
      if has(s("supplementary")) or has(s("supplementary-references")){block([Supplementary material is provided separately.])}
      if has(s("graphical-abstract")){block([The graphical abstract is provided separately.])}
      if named and has(s("coi-ethical-adherence")){block([The conflict-of-interest checklist is provided separately.])}
      if named and has(s("cover-letter")){block([The cover letter is provided separately.])}
    }
  }
}
