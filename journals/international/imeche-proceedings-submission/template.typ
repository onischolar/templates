#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x) = units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let enname(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let enunit(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact() = {
    if not meta.is_blind {
      let val = g("correspondence")
      if has(val) { block(width:100%,val) }
      if has(s("contact-details")) { s("contact-details");parbreak() }
      for x in a {
        let address=x.at("address",default:"")
        if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
        if has(x.at("email",default:"")) or x.at("corresponding",default:false){
          block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
        }
      }
    }
  }
  let part=g("document_part",d:"complete")
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))

  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt)
  show table:set text(size:12pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  if part=="supplement"{heading(numbering:none)[Supplementary material]}
  if has(meta.title){block(width:100%,below:12pt,text(size:12pt,weight:"bold",meta.title))}
  if a.len()>0{
    block(width:100%,below:8pt,a.map(x=>x.name).join(", "))
    for u in orgs {block(width:100%,u.name)}
  }
  if not meta.is_blind {contact()}

  if part!="supplement"{
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(s("abstract-other")){
      let lang=g("translated_abstract_language",d:"zh")
      let lbl=if lang=="zh"{[摘要]}else if lang=="fr"{[Résumé]}else if lang=="de"{[Zusammenfassung]}else{[Resumen]}
      if lang=="zh" {
        heading(numbering:none,text(font:zh-serif,lang:"zh",lbl))
        text(font:zh-serif,lang:"zh",s("abstract-other"))
      }else{
        heading(numbering:none,text(lang:lang,lbl))
        text(lang:lang,s("abstract-other"))
      }
    }
    s("body")
    if not meta.is_blind {
      sec("acknowledgements",[Acknowledgements])
      sec("author-contributions",[Author contributions])
    }
    let declarations=(("ethics",[Ethical considerations]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("conflicts",[Declaration of conflicting interest]),("funding",[Funding statement]),("data-availability",[Data availability]))
    if not meta.is_blind {
      heading(level:1,numbering:none,outlined:false)[Statements and Declarations]
      for (k,label) in declarations {
        heading(level:2,numbering:none,outlined:false,label)
        if has(s(k)){s(k)}else{[Not applicable]}
      }
    } else {
      let items=(("anonymous-ethics",[Ethical considerations]),("anonymous-consent",[Consent to participate]),("anonymous-consent-publication",[Consent for publication]),("anonymous-data-availability",[Data availability]),("anonymous-ai-declaration",[AI use declaration]))
      if items.any(x=>has(s(x.first()))) {
        heading(level:1,numbering:none,outlined:false)[Statements and Declarations]
        for (key,label) in items {if has(s(key)){sec(key,label)}}
      }
    }
    bib([References],12pt,15.6pt)
    if has(s("appendix")){
      let ap=s("appendix")
      let nodes=ap.fields().at("children",default:(ap,))
      let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
      counter(heading).update(0)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{numbering("A.1",i+1,..ns.pos().slice(1))})
          show heading.where(level:1):h=>block(width:100%,sticky:true,above:14pt,below:8pt,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:image):set figure(numbering:n=>[#letter#n])
          show figure.where(kind:table):set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          if starts.len()==0{heading(level:1,[Appendix])}
          nodes.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:nodes.len())).join()
        }
      }
    }
    if not meta.is_blind {
      for x in a.filter(x=>has(x.at("note",default:""))){block(width:100%,[#x.name: #x.note])}
    }
    if part=="complete"{sec("supplementary",[Supplementary material])}
    else if has(s("supplementary")){
      block(width:100%,text(style:"italic",[Supplementary material: use Document output → Supplementary material to export separately.]))
    }
  }else if has(s("supplementary")){
    set heading(numbering:none)
    s("supplementary")
    bib([References],12pt,15.6pt)
  }
}
