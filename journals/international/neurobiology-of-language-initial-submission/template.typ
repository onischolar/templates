#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k,b)=if named{k}else{b}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:10pt,spacing:15.6pt)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body#if not number-text(h.body).ends-with("."){[.]} ])
  show heading.where(level:5):h=>strong(emph([#h.body#if not number-text(h.body).ends-with("."){[.]} ]))
  set math.equation(numbering:"(1)")
  set table(align:left+top,stroke:(left:none,right:none,top:.5pt,bottom:.5pt),inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Contact details","contact-details");sect("Present address details","present-address");sect("Author note","author-note")
  }
  let abs()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    let lg=g("abstract_language")
    let other-lang=if lg.match(regex("^[a-z]{2,3}$"))!=none{lg}else{meta.lang_code}
    if available("abstract-other"){heading(numbering:none,if has(lg){[Abstract (#lg)]}else{[Additional-language abstract]})}
    {
      set text(lang:other-lang)
      if available("abstract-other"){s("abstract-other");parbreak()}
      if has(g("keywords_other")){block([#emph[Keywords:] #g("keywords_other")])}
    }
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let private()=if named{
    sect("Acknowledgements","acknowledgements");sect("Funding","funding");sect("Author contributions","author-contributions")
  }
  let declarations()={
    sect("Ethics statement",safe("ethics","ethics-blind"))
    sect("Consent to participate",safe("consent-participate","consent-blind"))
    sect("Consent for publication",safe("consent-publication","consent-publication-blind"))
    sect("Preregistration",safe("preregistration","preregistration-blind"))
    let dk=safe("data-availability","data-availability-blind")
    let ck=safe("code-availability","code-availability-blind")
    if available(dk) or available(ck){heading(numbering:none)[Data and code availability];s(dk);s(ck);parbreak()}
    let conflict=safe("conflicts","conflicts-blind")
    if available(conflict){sect("Competing interests",conflict)}else if g("conflict_status")=="none"{heading(numbering:none)[Competing interests];[The authors declare no competing interests.]}
    sect("AI use declaration",safe("ai-declaration","ai-declaration-blind"))
  }
  let appendix()={
    let material=s("appendix")
    if has(material){
      let pieces=material.at("children",default:(material,))
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
        pagebreak(weak:true)
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,strong([Appendix #letter#if lower(number-text(h.body)) not in ("appendix","appendix "+lower(letter)){linebreak();h.body}])))
          if cuts.len()==0{heading(level:1,[Appendix])}
          oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
        }
      }
    }
  }
  let supplement()={sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  let cover()=if named{title();ident();sect("Cover letter","cover-letter");sect("Suggested reviewers","suggested-reviewers");sect("Reviewers to exclude","excluded-reviewers")}
  if mode=="title"{title();ident();private()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{title();supplement();refs()}
  else{
    title()
    if named{ident();if available("body") or available("abstract"){pagebreak(weak:true);title()}}
    abs()
    if available("body"){oni-run-in-headings(s("body"),levels:(4,5))}
    s("tables");s("figures")
    private();declarations();refs();appendix()
    if mode=="complete"{
      if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()}
      if named and ("cover-letter","suggested-reviewers","excluded-reviewers").any(available){pagebreak(weak:true);cover()}
    }else{
      if ("supplement","supplementary-caption").any(available){block([Supplementary material is supplied separately.])}
      if named and ("cover-letter","suggested-reviewers","excluded-reviewers").any(available){block([Cover letter and reviewer information are supplied separately.])}
    }
  }
}
