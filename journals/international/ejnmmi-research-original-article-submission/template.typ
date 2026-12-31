#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let private=("ethics","consent-publication","data-availability","competing-interests","funding","author-contributions","declaration-of-generative-ai")
  let s(k)=slots.at(if meta.is_blind and k in private{"anonymous-"+k}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:a.map(x=>x.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",region:"GB",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},numbering-scope:"document")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,style:"italic",weight:"regular")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  show figure.caption:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  let sec(k,label) = if has(s(k)){
    let content=s(k)
    let pieces=content.at("children",default:(content,))
    if not pieces.any(x=>x.func()==heading and x.at("depth",default:0)==1){heading(numbering:none,label)}
    content
    parbreak()
  }
  let bib() = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,[References])
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
      else{s("bib_manual")}
    }
  }
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(size:16pt,weight:"bold",meta.title))}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.at("name",default:"")) or has(u.at("name_en",default:""))).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name})
  let orgs=a.map(units).flatten().dedup()
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v==u)+1)).join(",")
  let title-page()={
    title-line()
    if a.len()>0 {
      block(width:100%,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      let ca=a.filter(x=>x.at("corresponding",default:false))
      if ca.len()==0{let mail=a.filter(x=>has(x.at("email",default:"")));ca=mail.slice(0,calc.min(1,mail.len()))}
      for x in ca{block([*Corresponding author:* #x.name#if has(x.at("email",default:"")){[, #x.email]}])}
      if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
      s("correspondence")
    }
  }
  let mode=g("document_mode",d:"manuscript")
  let supplementary()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:n=>"S"+str(n))
    sec("appendix",[Additional file])
    sec("supplementary",[Supporting information])
  }
  if mode=="supplement"{title-line();supplementary();bib();return}
  title-page()
  let ab=("abstract","abstract-background","abstract-methods","abstract-results","abstract-conclusions")
  if ab.any(k=>has(s(k))){
    heading(numbering:none,[Abstract])
    s("abstract")
    let background=(s("abstract-background"),s("abstract-methods")).filter(has)
    if background.len()>0{block([*Background:* #background.join([ ])])}
    if has(s("abstract-results")){block([*Results:* #s("abstract-results")])}
    if has(s("abstract-conclusions")){block([*Conclusions:* #s("abstract-conclusions")])}
  }
  if has(s("trial-registration")){block([*Trial registration:* #s("trial-registration")])}
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  sec("introduction",[Background])
  let ai=s("declaration-of-generative-ai")
  let body=s("body")
  if has(s("methods")){sec("methods",[Methods]);if has(ai){block([*Use of generative AI:* #ai])}}
  if has(body){
    let nodes=body.at("children",default:(body,))
    let done=has(s("methods"))
    for x in nodes{
      x
      if not done and x.func()==heading and x.at("depth",default:0)==1 and x.body in ([Methods],[Materials and Methods]){
        if has(ai){block([*Use of generative AI:* #ai])}
        done=true
      }
    }
    if not done and has(ai){sec("declaration-of-generative-ai",[Use of generative AI])}
  }else if not has(s("methods")) and has(ai){sec("declaration-of-generative-ai",[Use of generative AI])}
  sec("results",[Results])
  sec("discussion",[Discussion])
  sec("conclusions",[Conclusions])
  sec("abbreviations",[List of abbreviations])
  let declarations=(("ethics",[Ethics approval and consent to participate]),("consent-publication",[Consent for publication]),("data-availability",[Availability of data and materials]),("competing-interests",[Competing interests]),("funding",[Funding]),("author-contributions",[Authors’ contributions]),("acknowledgements",[Acknowledgements]))
  let not-app=str(g("not_applicable_declarations")).split(regex("\s*;\s*"))
  if has(body) or ab.any(k=>has(s(k))) or declarations.any(x=>has(s(x.first()))){
    heading(numbering:none,[Declarations])
    for (k,label) in declarations{
      if not meta.is_blind or k!="acknowledgements"{
        heading(level:2,numbering:none,label)
        if has(s(k)){s(k)}
        else if meta.is_blind and k in ("funding","author-contributions","competing-interests"){[Withheld for anonymous review.]}
        else if k in not-app or label.at("text",default:"") in not-app or k=="acknowledgements"{[Not applicable]}
        else{[]}
        parbreak()
      }
    }
    if not meta.is_blind{sec("authors-information",[Authors’ information])}
  }
  bib()
  sec("figure-legends",[Figure legends])
  sec("tables",[Tables])
  sec("figures",[Figures])
  if mode=="review-copy"{supplementary()}
  else if has(s("appendix")) or has(s("supplementary")){block([Supporting material is supplied as a separate file.])}
}
