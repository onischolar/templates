#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("competing-interests", "anonymous-competing-interests"), ("consent", "anonymous-consent"), ("data-availability", "anonymous-data-availability"), ("ethics-statement", "anonymous-ethics-statement")) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12pt,all:false),leading:6pt,spacing:6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:it=>context block(width:100%,sticky:true,above:14pt,below:6pt,{
    set par(first-line-indent:0pt)
    let n=if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
    text(size:if it.depth==1{14pt}else if it.depth==2{12pt}else{11pt},weight:if it.depth<=2{"bold"}else{"regular"},style:if it.depth>=3{"italic"}else{"normal"},[#n#if has(n){h(.4em)}#it.body])
  })
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:8pt,below:8pt)
  set table(inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let part(k,title,numbered:false)={
    if has(s(k)){
      let c=s(k)
      let children=c.fields().at("children",default:(c,))
      if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:if numbered{"1"}else{none},title)}
      c;parbreak()
    }
  }
  let bib()={
    let b=s("bibliography")
    let manual=s("bib_manual")
    if has(b) or has(manual){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:11pt,leading:4pt,entry-spacing:3pt,hanging-indent:18pt)}else{manual}
    }
  }
  let appendix()={
    if has(s("appendix")){
      let c=s("appendix")
      let children=c.fields().at("children",default:(c,))
      if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      c;parbreak()
    }
  }
  if g("document_mode",d:"complete")=="supplement"{
    if has(meta.title){block(below:12pt,text(size:16pt,weight:"bold",meta.title))}
    appendix()
    part("supporting-information","Supplementary information")
    bib()
  }else{
    block(width:100%,{
      set par(first-line-indent:0pt,leading:6pt,spacing:4pt,justify:false)
      text(size:11pt,if g("article_type")=="review"{[Review Article]}else{[Research Article]})
      parbreak()
      if has(meta.title){block(below:12pt,sticky:authors.len()>0,text(size:16pt,weight:"bold",meta.title))}
      if authors.len()>0{
        let names=authors.map(a=>{
          let marks=units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(",")
          [#a.name#if has(marks){super(marks)}#if a.at("corresponding",default:false){super("*")}]
        })
        names.join([ · ]);parbreak()
        for (i,u) in affiliations.enumerate(){[#super(str(i+1)) #u];parbreak()}
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0{let candidates=authors.filter(a=>has(a.at("email",default:"")));if candidates.len()>0{contacts=(candidates.first(),)}}
        for a in contacts{[*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}];parbreak()}
      }
      if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
      let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
      if terms.len()>0{block(above:6pt,[*Keywords:* #terms.join(" · ")])}
    })
    part("introduction","Introduction",numbered:true)
    part("methods","Methods",numbered:true)
    if has(s("body")){s("body");parbreak()}
    part("results","Results",numbered:true)
    part("discussion","Discussion",numbered:true)
    part("conclusion","Conclusion",numbered:true)
    if named{part("acknowledgements","Acknowledgements");part("funding","Funding");part("author-contributions","Author contributions")}
    part("data-availability","Data availability")
    part("competing-interests","Conflict of interest")
    part("ethics-statement","Ethical approval")
    part("consent","Consent")
    appendix()
    bib()
    if g("document_mode",d:"complete")=="complete"{
      part("figure-legends","Figure legends")
      part("tables","Tables")
      part("figures","Figures")
      part("supporting-information","Supplementary information")
    }
  }
}
