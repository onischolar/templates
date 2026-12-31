#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"review-copy")
  let named=not meta.is_blind
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  let kind=g("article_type",d:"research")
  let kinds=(research:"Original Research Article",review:"Review",consensus:"Consensus Statement",methods:"Methods",short:"Short Communication")
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:align(left,text(size:10pt)[Health Psychology Research]),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:8.7pt,spacing:12pt,justify:true)
  set heading(numbering:"1.1.")
  show heading: set par(first-line-indent:0pt,leading:8.7pt,spacing:12pt,justify:false)
  show heading: set block(width:100%,above:16pt,below:8pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set heading(numbering:none)
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5): set heading(numbering:none)
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:5pt)
  show figure.caption: set text(size:10pt)
  show figure.caption: set par(first-line-indent:0pt,leading:7.25pt,spacing:7pt,justify:false)
  show figure.caption: set block(width:100%,sticky:true)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:5pt,stroke:(x:none,y:.5pt))
  show table.cell: set text(size:10pt)
  show table.cell: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show raw.where(block:true): oni-raw-block
  let flow(x)={if has(x){x}}
  let titleline()={
    set par(first-line-indent:0pt)
    block(emph(kinds.at(kind,default:"Original Research Article")))
    if has(title){block(width:100%,sticky:true,strong(title))}
  }
  let sec(t,k,fallback:none)={
    if has(s(k)) or fallback!=none{
      heading(numbering:none,t)
      flow(if has(s(k)){s(k)}else{fallback})
      parbreak()
    }
  }
  let affs(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-aff=authors.map(affs).flatten().dedup()
  let equal(a)=a.at("equal_contribution",default:false)
  let ident()={
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8pt)
    if authors.len()>0{
      let cor=authors.filter(a=>a.at("corresponding",default:false))
      if cor.len()==0{
        let email-authors=authors.filter(a=>has(a.at("email",default:"")))
        if email-authors.len()>0{cor=(email-authors.first(),)}
      }
      let ns(a)=affs(a).map(u=>str(all-aff.position(v=>v==u)+1)).join(",")
      block(width:100%,authors.map(a=>[#a.name#super([#ns(a)#if equal(a){[†]}#if a in cor{"*"}])]).join(", "))
      for (i,u) in all-aff.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      if authors.any(equal){block([#super[†] These authors contributed equally to this work.])}
      for a in cor{
        block([#super("*") Corresponding author: #a.name#if has(a.at("email",default:"")){[ (#a.email)]}])
        if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      }
      for a in authors{
        if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
      }
    }
    sec("Contact details","contact-details")
    sec("Author note","author-note")
  }
  let abstract(compact:false)={
    let fields=(("Background","abstract-background"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    let structured=fields.any(p=>has(s(p.at(1))))
    {
      set par(first-line-indent:0pt,leading:if compact{1.8pt}else{8.7pt},spacing:8pt)
      if has(s("abstract")) or structured{
        block(width:100%,sticky:true,strong[Abstract])
        if kind=="research" and structured{
          for (label,key) in fields{
            if has(s(key)){block([#strong[#label:] #s(key)])}
          }
          flow(s("abstract"))
        }else{
          flow(s("abstract"))
          for (label,key) in fields{if has(s(key)){block([#strong[#label:] #s(key)])}}
        }
      }
      if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    }
  }
  let declared()={
    if named{
      heading(numbering:none)[Acknowledgments]
      flow(if has(s("acknowledgements")){s("acknowledgements")}else{[None.]})
      heading(numbering:none)[Funding]
      flow(s("funding"))
      heading(numbering:none)[Conflict of interest]
      flow(s("conflicts"))
      heading(numbering:none)[Author contributions]
      if has(s("author-contributions")){s("author-contributions")}
      else if authors.len()==1{[This is a single-authored paper.]}
      heading(numbering:none)[Ethics approval and consent to participate]
      flow(s("ethics"))
      flow(s("consent-participate"))
      heading(numbering:none)[Consent for publication]
      flow(s("consent-publication"))
      heading(numbering:none)[Availability of data]
      flow(s("data-availability"))
      let disclosures=(s("further-disclosure"),s("ai-declaration")).filter(has).dedup()
      if disclosures.len()>0{
        heading(numbering:none)[Further disclosure]
        for entry in disclosures{entry;parbreak()}
      }
    }else if has(s("ai-declaration-blind")){sec("Further disclosure","ai-declaration-blind")}
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:12pt)}
      else{s("bib_manual")}
    }
  }
  let supplement()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    sec("Supplementary material","supplement")
    sec("Appendix","appendix")
  }
  if mode=="title"{
    titleline()
    if named{ident()}
    abstract(compact:true)
    declared()
  }else if mode=="supplement"{
    titleline()
    supplement()
    if has(s("supplement")) or has(s("appendix")){refs()}
  }else if mode=="cover"{
    heading(numbering:none)[Cover letter]
    titleline()
    if named{ident();flow(s("cover-letter"))}
  }else{
    titleline()
    if named{ident()}
    abstract()
    if has(s("graphical-abstract")){
      heading(numbering:none)[Graphical abstract]
      {
        set figure(numbering:none)
        flow(s("graphical-abstract"))
      }
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
    }
    flow(s("body"))
    sec("Additional figures","figures")
    sec("Additional tables","tables")
    if mode=="review-copy"{
      declared()
      refs()
      if has(s("supplement")) or has(s("appendix")){pagebreak(weak:true);supplement()}
      if named{sec("Cover letter","cover-letter")}
    }else{
      if not named and has(s("ai-declaration-blind")){sec("Further disclosure","ai-declaration-blind")}
      refs()
    }
  }
}
