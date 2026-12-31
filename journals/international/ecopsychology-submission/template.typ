#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"review-copy")
  let kind=g("article_type",d:"research")
  let named=not meta.is_blind
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let flow(x)={if has(x){oni-run-in-headings(x)}}
  let sec(t,k)={if has(s(k)){heading(numbering:none,t);flow(s(k));parbreak()}}
  let titleline(t:title)={if has(t){block(width:100%,sticky:true,below:15.6pt,align(center,strong(t)))}}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let ident()={
    set par(first-line-indent:0pt,leading:15.6pt,spacing:12pt)
    for a in authors{
      block(strong(a.name))
      for u in aff(a){block(u)}
      let fields=(a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")).filter(has)
      if fields.len()>0{block(fields.join("; "))}
      if a.at("corresponding",default:false){block([Corresponding author])}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
    if not authors.any(a=>a.at("corresponding",default:false)){
      let email-auth=authors.filter(a=>has(a.at("email",default:"")))
      if email-auth.len()>0{block([Corresponding author: #email-auth.first().name])}
    }
    sec("Contact details","contact-details")
    sec("Author note","author-note")
  }
  let declarations()={
    if named{
      sec("Acknowledgments","acknowledgements")
      heading(numbering:none)[Author Contributions]
      flow(s("author-contributions"))
      heading(numbering:none)[Statements and Declarations]
      for (label,key) in (
        ("Ethical considerations","ethics"),
        ("Consent to participate","consent-participate"),
        ("Consent for publication","consent-publication"),
        ("Declaration of conflicting interest","conflicts"),
        ("Funding statement","funding"),
        ("Data availability","data-availability"),
      ){
        heading(level:2,numbering:none,label)
        flow(if has(s(key)){s(key)}else{[Not applicable]})
      }
      sec("AI use disclosure","ai-declaration")
    }
  }
  let abstract()={
    if kind in ("research","theory","review") or mode=="review-copy"{
      if has(s("abstract")) or has(g("trial_registration")){
        heading(numbering:none)[Abstract]
        {
          set par(first-line-indent:0pt)
          flow(s("abstract"))
          if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
        }
      }
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let bodyflow()={
    let b=s("body")
    let declarations2()={
      for (label,key) in (("Ethical considerations","ethics-blind"),("Consent to participate","consent-participate-blind"),("Consent for publication","consent-publication-blind"),("Data availability","data-availability-blind")){
        if has(s(key)){heading(level:2,numbering:none,label);flow(s(key))}
      }
    }
    if has(b){
      let p=if b.has("children"){b.children}else{(b,)}
      let m=p.position(x=>x.func()==heading and x.body in ([Method],[Methods],[METHOD],[METHODS],[Materials and methods],[Materials and Methods]))
      let end=if m==none{p.len()}else{range(m+1,p.len()).find(i=>p.at(i).func()==heading and p.at(i).at("depth",default:1)==1)}
      let stop=if end==none{p.len()}else{end}
      flow(p.slice(0,stop).join())
      if not named{declarations2()}
      flow(p.slice(stop).join())
    }else if not named{declarations2()}
    if not named{sec("AI use disclosure","ai-declaration-blind")}
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let appendix()={
    let material=s("appendix")
    if has(material){
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=cuts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #letter.]}else{[]})
          if cuts.len()==0{heading(level:1)[Appendix]}
          flow(pieces.slice(start,end).join())
        }
      }
    }
  }
  if mode=="title"{titleline();if named{ident();declarations()}}
  else if mode=="supplement"{titleline(t:[Supplementary material]);titleline();flow(s("supplement"));refs()}
  else if mode=="cover"{titleline(t:[Cover letter]);titleline();if named{ident();flow(s("cover-letter"))}}
  else{
    titleline()
    if named{
      ident()
      if mode=="review-copy"{declarations();pagebreak(weak:true);titleline()}
    }
    abstract()
    bodyflow()
    sec("Additional figures","figures")
    sec("Additional tables","tables")
    refs()
    appendix()
    if mode=="review-copy"{
      sec("Supplementary material","supplement")
      if named{sec("Cover letter","cover-letter")}
    }
  }
}
