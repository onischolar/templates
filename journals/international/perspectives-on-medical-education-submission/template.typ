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
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set table(align:left+top,stroke:(left:none,right:none,top:.5pt,bottom:.5pt),inset:(x:4pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set text(size:12pt)
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(text(size:16pt,meta.title))))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let article-type=if g("article_type")=="review"{"Review"}else{"Original Research"}
  let ident()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (lab,x) in (("Present address",a.at("present_address",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(x){block([#lab: #x])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author credentials and roles","author-credentials");sect("Contact details","contact-details");sect("Present address details","present-address");sect("Author note","author-note")
  }
  let titlepage()={
    title();block(article-type);ident()
    for (lab,k) in (("Main text word count","word_count"),("Abstract word count","abstract_word_count"),("Number of figures","figure_count"),("Number of tables","table_count")){
      if has(g(k)){block([#lab: #g(k)])}
    }
    if named{sect("Funding information","funding")}
  }
  let abstract()={
    let fields=(("Introduction",("abstract-introduction","abstract-background")),("Methods",("abstract-methods","abstract-method")),("Results",("abstract-results",)),("Discussion",("abstract-discussion","abstract-conclusion","abstract-conclusions")))
    if available("abstract") or fields.any(p=>p.last().any(available)){heading(numbering:none)[Abstract]}
    if available("abstract"){s("abstract");parbreak()}
    for (lab,ks) in fields{if ks.any(available){block(width:100%,[#strong(lab): #ks.filter(available).map(s).join([ ])])}}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.35in)}else{s("bib_manual")}
  }
  let method-keys=(safe("ethics","ethics-blind"),safe("consent-participate","consent-blind"),safe("consent-publication","consent-publication-blind"),safe("ai-methods","ai-methods-blind"),safe("ai-declaration","ai-declaration-blind"),safe("permissions","permissions-blind"))
  let methods-extra()={
    for (i,k) in method-keys.enumerate(){if i not in (3,4) and available(k){block([#strong(("Ethics approval","Consent to participate","Consent for publication","","","Permissions").at(i)): #s(k)])}}
    let ai=method-keys.slice(3,5).filter(available)
    if ai.len()>0{block([*Artificial intelligence disclosure:* #ai.map(s).join([ ])])}
  }
  let flow()={
    let sequence=(("introduction","Introduction"),("methods","Methods"),("results","Results"),("discussion","Discussion"))
    let keys=sequence.map(p=>p.first())
    let b=s("body")
    let bits=if available("body"){b.at("children",default:(b,))}else{()}
    let groups=()
    let group=(head:none,items:())
    for item in bits{
      if item.func()==heading and item.depth==1{if group.head!=none or group.items.len()>0{groups.push(group)};group=(head:item,items:())}else{group.items.push(item)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let matches(h)=if h==none{()}else{
      let k=lower(number-text(h.body))
      if k in ("results and discussion","results & discussion"){("results","discussion")}
      else{let k=(background:"introduction",method:"methods","materials and methods":"methods",methodology:"methods","implications for research, practice and policy":"implications","implications for research practice and policy":"implications").at(k,default:k);if k in keys{(k,)}else{()}}
    }
    let represented=groups.map(x=>matches(x.head)).flatten()
    let emitted=()
    for group in groups{
      let match=matches(group.head)
      if match.len()>0{
        let at=keys.position(k=>k==match.first())
        for (key,h) in sequence.slice(0,at){if key not in represented and key not in emitted{
          if available(key){sect(h,key)}
          if key=="methods" and method-keys.any(available){if not available(key){heading(numbering:none)[Methods]};methods-extra()}
          emitted.push(key)
        }}
      }
      if group.head!=none{group.head}
      for key in match{if key not in emitted and available(key){s(key);parbreak()}}
      oni-run-in-headings(group.items.join(),levels:(3,))
      if "methods" in match and "methods" not in emitted{methods-extra()}
      emitted+=match
      parbreak()
    }
    for (key,h) in sequence{if key not in emitted{
      if available(key){sect(h,key)}
      if key=="methods" and method-keys.any(available){if not available(key){heading(numbering:none)[Methods]};methods-extra()}
    }}
    s("tables");s("figures")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(x=>has(x) and (cap==none or number-text(x)!=number-text(cap)))
        let n=numbering("1",counter(figure.where(kind:image)).at(f.location()).first())
        pdf.artifact([#metadata((n:n,body:original,title:cap,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if descriptions.len()>0{descriptions.join("; ")}else{none}))<pme-figure>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[Figure #n is supplied separately.])}
      }else if not source-only{f}
    }
    if source-only{
      show text:none
      show raw:none
      show list:none
      show enum:none
      show line:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:none
      show table:none
      show parbreak:none
      show pagebreak:none
      set heading(outlined:false)
      pdf.artifact(body)
    }else{body}
  }
  let figures(legends-only:false)=context{
    let rows=query(<pme-figure>).map(m=>m.value)
    if legends-only and (rows.len()>0 or available("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure titles, legends and alt text]}
    for (i,r) in rows.enumerate(){
      if not legends-only{if i>0{pagebreak(weak:true)};align(center,r.body)}
      block(width:100%,sticky:true,[#strong([Figure #r.n:]) #r.title])
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
      block([*Alt text:* #if r.alt!=none{r.alt}else{[Description not provided.]}])
    }
    if legends-only{s("figure-legends")}
  }
  let supplement()={sect("Appendix","appendix");sect("Supplementary material","supplement");sect("Supplementary files","supplementary-caption")}
  let cover()=if named{title();block(article-type);ident();sect("Cover letter","cover-letter")}
  let declarations()={
    let dk=safe("data-availability","data-availability-blind")
    if available(dk) or available("supplementary-caption"){heading(numbering:none)[Data Accessibility];s(dk);s("supplementary-caption");parbreak()}
    if named{sect("Acknowledgements","acknowledgements");sect("Funding information","funding")}
    let ck=safe("conflicts","conflicts-blind")
    if available(ck){sect("Competing interests",ck)}else if g("conflict_status")=="none"{heading(numbering:none)[Competing interests];[The authors have no competing interests to declare.]}
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{cover()}
  else if mode=="response"{if named{sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:none
    capture(flow(),source-only:true)
    figures()
  }else{
    if named{titlepage();if available("body") or available("abstract"){pagebreak(weak:true)}}
    title()
    abstract()
    capture(flow())
    declarations();refs()
    figures(legends-only:true)
    if mode=="complete"{
      pagebreak(weak:true);figures()
      supplement()
      if named{sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}
    }else{
      if available("appendix") or available("supplement"){block([Supplementary material is supplied separately.])}
      if named and (available("cover-letter") or available("response-to-reviewers")){block([A cover letter and reviewer response may accompany the submission.])}
    }
  }
}
