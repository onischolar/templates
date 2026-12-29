#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, d: "")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let a=if meta.is_blind {()}else{meta.authors}
  let s(k)=slots.at(if meta.is_blind and k in ("ethics-approval","consent-to-participate","consent-for-publication","conflicts","funding","data-availability") {k+"-blind"}else{k},default:[])
  let mode=g("document_part",d:"main")
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let mark(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  set document(title:if has(meta.title){meta.title}else{none},author:a.map(x=>x.name))
  set page(paper:"a4",margin:18mm,numbering:"1",number-align:right,header:context {
    if counter(page).get().first()>1 {
      set text(size:9pt,font:latin-sans)
      [The International Journal of Robotics Research]
      line(length:100%,stroke:.4pt)
    }
  })
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:2.2pt,spacing:5pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading.where(level:4):set heading(numbering:none)
  show heading: h=>block(sticky:true,above:8pt,below:5pt,text(font:latin-sans,size:if h.level==1{11.5pt}else{10.5pt},weight:if h.level==1{"bold"}else{"regular"},style:if h.level>1{"italic"}else{"normal"},h))
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption: set text(size:9pt,font:latin-sans)
  show figure.caption: set par(justify:false,leading:2pt)
  set table(inset:3pt)
  show table:set text(size:9pt)
  let front={
    if has(meta.title){block(width:100%,below:12pt,text(size:18pt,font:latin-sans,weight:"bold",meta.title))}
    if a.len()>0{
      block(width:100%,below:6pt,text(size:12pt,font:latin-sans,weight:"bold",a.map(x=>[#x.name#if has(mark(x)){super(mark(x))}]).join(", ",last:" and ")))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:9pt)[#super(str(i+1)) #u.name])}
      for x in a{
        if has(x.at("email",default:"")) or x.at("corresponding",default:false){
          block(width:100%,text(size:9pt)[#if x.at("corresponding",default:false){strong[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #link("mailto:"+x.email,x.email)]}])
        }
        if has(x.at("note",default:"")){block(text(size:9pt,x.note))}
        if has(x.at("present_address",default:"")){block(text(size:9pt)[Present address: #x.present_address])}
        if has(x.at("orcid",default:"")){block(text(size:9pt)[ORCID: #x.orcid])}
        if has(x.at("address",default:"")) and not units(x).any(u=>x.address==u.name){block(text(size:9pt,x.address))}
      }
    }
    if has(s("abstract")){
      block(width:100%,above:10pt,below:6pt,text(font:latin-sans)[*Abstract*\ #s("abstract")])
    }
    if has(g("trial_registration")) and not meta.is_blind{block(text(size:9pt,g("trial_registration")))}
    if meta.keywords_list.len()>0{block(width:100%,above:5pt,below:10pt,text(font:latin-sans)[*Keywords*\ #meta.keywords_list.join(", ")])}
  }
  let group(k,title)=if has(s(k)){heading(numbering:none,outlined:false,title);s(k)}
  let pls()={
    if has(g("plain_language_title")){heading(numbering:none,outlined:false)[Plain language title];g("plain_language_title");parbreak()}
    group("plain-language-summary",[Plain language summary])
  }
  let novelty()=group("novelty-statement",[Novelty statement])
  let decl(k,title)={
    heading(numbering:none,outlined:false,level:2,title)
    if has(s(k)){s(k)}
    else{[Not applicable]}
  }
let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:8pt,below:5pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  if mode=="plain-language-summary" {pls()}
  else if mode=="novelty-statement"{novelty()}
  else{
    front
    if mode=="main"{
      if has(g("plain_language_title")) or has(s("plain-language-summary")){text(size:9pt)[Plain language title and summary are entered in the submission system.];parbreak()}
      if has(s("novelty-statement")){text(size:9pt)[The novelty statement accompanies submission separately.];parbreak()}
    }
    columns(2,gutter:4.2mm)[
      #slots.body
      #if not meta.is_blind{
        group("acknowledgements",[Acknowledgements])
        heading(numbering:none,outlined:false)[Author Contributions]
        s("author-contributions")
      }
      #heading(numbering:none,outlined:false)[Statements and Declarations]
      #decl("ethics-approval",[Ethical considerations])
      #decl("consent-to-participate",[Consent to participate])
      #decl("consent-for-publication",[Consent for publication])
      #decl("conflicts",[Declaration of conflicting interest])
      #decl("funding",[Funding statement])
      #decl("data-availability",[Data availability])
      #group("supplement",[Supplemental material])
      #group("endnotes",[Notes])
      #if has(s("bibliography")) or has(s("bib_manual")){
        heading(numbering:none,outlined:false)[References]
        if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:3pt,hanging-indent:10pt)}
        else{s("bib_manual")}
      }
      #if not meta.is_blind{group("biography",[Author biography]);group("author-biographies",[Author biographies])}
      #render-appendix()
    ]
    if mode=="complete"{pls();novelty()}
  }
}
