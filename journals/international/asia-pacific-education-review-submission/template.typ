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
  set table(align:left+top,inset:(x:4pt,y:4pt))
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
    sect("Author note","author-note")
    for a in authors{
      let info=(("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))).filter(p=>has(p.at(1)))
      if info.len()>0{block([#strong(a.name)#if a.at("corresponding",default:false){[ (corresponding author)]}: #info.map(p=>[#p.at(0): #p.at(1)]).join([; ])])}
    }
    sect("Contact details","contact-details");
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
  let declarations()={
    if named{sect("Acknowledgements","acknowledgements");sect("Funding","funding");sect("Author contributions","author-contributions")}
    sect("Data availability",safe("data-availability","data-availability-blind"))
    sect("Ethical approval",safe("ethics-statement","ethics-statement-blind"))
    sect("Consent to participate",safe("consent","consent-blind"))
    sect("Consent for publication",safe("consent-publication","consent-publication-blind"))
    sect("Competing interests",safe("competing-interests","competing-interests-blind"))
    sect("AI use",safe("ai-declaration","ai-declaration-blind"))
  }
  let title-page()={
    if has(meta.title){v(72pt)}
    title()
    if named{
      ident()
      sect("Funding","funding")
      sect("Author contributions","author-contributions")
      sect("Acknowledgements","acknowledgements")
      sect("Data availability","data-availability")
      sect("Ethical approval","ethics-statement")
      sect("Consent to participate","consent")
      sect("Consent for publication","consent-publication")
      sect("Competing interests","competing-interests")
      sect("AI use","ai-declaration")
    }
  }
  let cover()=if named{title();sect("Cover letter","cover-letter")}
  if mode=="title"{title-page();return}
  if mode=="cover"{cover();return}
  if mode=="response"{if named{sect("Response to reviewers","reviewer-response")};return}
  if mode=="supplement"{sect("Supplementary material","supplementary");return}
  if named{
    if mode=="complete"{title-page()}
    else{if has(meta.title){v(72pt)};title();ident()}
    if available("abstract") or meta.keywords_list.len()>0 or available("body"){pagebreak(weak:true)}
  }
  abs()
  if available("body"){
    if available("abstract") or meta.keywords_list.len()>0{pagebreak(weak:true)}
    title()
    oni-run-in-headings(s("body"),levels:(4,5))
  }else if not named and not available("abstract") and meta.keywords_list.len()==0{title()}
  s("tables");s("figures")
  if mode=="complete" and named{
    // Declarations are in named title page above; no duplicate.
    none
  }else{declarations()}
  refs();appendix()
  if available("supplementary"){
    if mode=="complete"{sect("Supplementary material","supplementary")}
    else{block([Supplementary material is supplied separately.])}
  }
  if mode=="complete" and named{if available("cover-letter"){pagebreak(weak:true);cover()};if available("reviewer-response"){pagebreak(weak:true);sect("Response to reviewers","reviewer-response")}}
}
