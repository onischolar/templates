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
  set page(paper:"us-letter",margin:1in,header:context pdf.artifact({
    set text(font:("Times New Roman",)+latin-serif,size:12pt)
    grid(columns:(1fr,auto),if has(g("running_head")){upper(g("running_head"))},counter(page).display("1"))
  }))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors{
      align(center,block([#a.name#if a.at("corresponding",default:false){super[\*]}]))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{align(center,block(units.join("; ")))}
    }
    sect("Author biographies","author-biography")
    for a in authors{
      let info=(("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))).filter(p=>has(p.at(1)))
      if info.len()>0{block([#strong(a.name)#if a.at("corresponding",default:false){[ (corresponding author)]}: #info.map(p=>[#p.at(0): #p.at(1)]).join([; ])])}
    }
    sect("Contact details","contact-details");sect("Present address details","present-address")
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let abs()={
    if available("abstract"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract");parbreak()}}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}

  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let private()=if named and (("author-note","acknowledgements","funding","author-contributions","conflicts").any(available) or g("conflict_status")=="none"){
    heading(numbering:none)[Author Note]
    for (lab,k) in (("","author-note"),("Acknowledgments","acknowledgements"),("Funding","funding"),("Author contributions","author-contributions"),("Conflicts of interest","conflicts")){
      if available(k){if has(lab){strong([#lab: ])};s(k);parbreak()}
    }
    if not available("conflicts") and g("conflict_status")=="none"{[The authors declare no competing interests.]}
  }
  let declarations()={
    sect("Ethics statement",safe("ethics","ethics-blind"))
    sect("Consent to participate",safe("consent-participate","consent-blind"))
    sect("Consent for publication",safe("consent-publication","consent-publication-blind"))
    let dk=safe("data-availability","data-availability-blind")
    let mk=safe("materials-availability","materials-availability-blind")
    let ck=safe("code-availability","code-availability-blind")
    let pk=safe("preregistration","preregistration-blind")
    let op=safe("open-practices","open-practices-blind")
    if (dk,mk,ck,pk,op).any(available){
      heading(numbering:none)[Data and materials availability]
      s(op)
      for (lab,k) in (("Data availability",dk),("Materials availability",mk),("Code availability",ck),("Preregistration",pk)){
        if available(k){strong([#lab: ]);s(k);parbreak()}
      }
    }
    let conflict=safe("conflicts","conflicts-blind")
    if not named and available(conflict){sect("Competing interests",conflict)}else if not named and g("conflict_status")=="none"{heading(numbering:none)[Competing interests];[The authors declare no competing interests.]}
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
  if mode=="title"{if named{v(110.4pt)};title();ident();private()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{title();supplement();refs()}
  else{
    if named{v(110.4pt);title();ident();private();if available("body") or available("abstract"){pagebreak(weak:true)}}
    title();if not named and has(g("word_count")){block([Word count: #g("word_count")])};abs()
    if available("body"){oni-run-in-headings(s("body"),levels:(4,5))}
    s("tables");s("figures")
    declarations();refs();appendix()
    if mode=="complete"{
      if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()}
      if named and ("cover-letter","suggested-reviewers","excluded-reviewers").any(available){pagebreak(weak:true);cover()}
    }else{
      if ("supplement","supplementary-caption").any(available){block([Supplementary material is supplied separately.])}
      if named and ("cover-letter","suggested-reviewers","excluded-reviewers").any(available){block([Cover letter and reviewer information are supplied separately.])}
    }
  }
}
