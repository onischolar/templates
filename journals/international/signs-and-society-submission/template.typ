#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript","accepted")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:none,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):h=>emph([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Department",a.at("department",default:"")),("Location",a.at("location",default:"")),("Author note",a.at("note",default:"")),("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#label: #v])}}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
  }
  let declarations()=if named{
    sect("Author note","author-note")
    sect("Author degrees","author-degree")
    sect("Present address details","present-address")
    sect("Author contributions","author-contributions")
    if ("ethics","consent-participate","consent-publication","conflicts","funding","data-availability").any(available){heading(numbering:none)[Statements and Declarations]}
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Data availability","data-availability")) {
      if available(k){heading(level:2,numbering:none,label);s(k);parbreak()}
    }
    sect("Permissions","permissions")
    if available("ai-declaration"){sect("AI use disclosure","ai-declaration")}else{sect("AI use disclosure","anonymous-ai-declaration")}
  }
  let titlepage()={
    title()
    author-block()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    declarations()
    if available("funding"){sect("Funding","funding")};if available("acknowledgements"){sect("Acknowledgments","acknowledgements")}
  }
  let abs-keys=("abstract",)
  let abs()={
    if abs-keys.any(available){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      if available("abstract"){s("abstract");parbreak()}

    }
    keys()
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){x}
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(clearance:10pt,gap:7pt)
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n appears after the references.]))}
          else{f}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table appears after the references.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if kind==table and r.n!=none{
        block(width:100%,above:0pt,below:8pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:8pt,sticky:true,emph(r.title))}
      }
      if kind==table{block(width:100%,breakable:true,r.body)}else{align(center,r.body)}
      if kind==image and r.n!=none{block(width:100%,[#strong[#r.supplement #r.n.] #r.title]);block(width:100%,[#strong[Alt text:] #if has(r.alt) and number-text(r.alt)!=number-text(r.title) and number-text(r.alt)!="Figure"{r.alt}else{[A meaningful image description is needed.]}])}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let legends()=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rows.len()>0 or available("figure-legends"){
      pagebreak(weak:true)
      heading(numbering:none)[Figure legends]
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      for r in rows{
        if r.n!=none{block(width:100%,[#strong[#r.supplement #r.n.] #r.title])}
        if has(r.alt) and number-text(r.alt)!=number-text(r.title) and number-text(r.alt)!="Figure"{block(width:100%,[#strong[Alt text:] #r.alt])}
        if r.translated!=none{block(r.translated)}
        // Figure notes remain attached to embedded source figures.
      }
      if available("figure-legends"){s("figure-legends")}
    }
  }
  let body-with-methods()={
    let k=if named{"ai-methods"}else{"ai-methods-blind"}
    let b=s("body")
    if not available(k){b}
    else if not has(b){sect("Methodological note",k)}
    else{
      let cs=if b.has("children"){b.children}else{(b,)}
      let i=cs.position(c=>c.func()==heading and lower(number-text(c.body)) in ("method","methods","methodology","materials and methods"))
      if i==none{b;sect("Methodological note",k)}
      else{
        let lev=cs.at(i).at("depth",default:1)
        let later=range(i+1,cs.len()).find(j=>cs.at(j).func()==heading and cs.at(j).at("depth",default:1) <= lev)
        let stop=if later==none{cs.len()}else{later}
        cs.slice(0,stop).join();parbreak();[#strong[AI-assisted methods:] #s(k)];parbreak();cs.slice(stop).join()
      }
    }
  }
  let appendices()=if available("appendix"){
    let b=s("appendix")
    let cs=if b.has("children"){b.children}else{(b,)}
    let cuts=range(cs.len()).filter(i=>cs.at(i).func()==heading and cs.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let stop=cuts.at(i+1,default:cs.len())
      let begin=if cuts.len()>0{cuts.at(i)}else{0}
      let head=if cuts.len()>0{cs.at(begin).body}else{none}
      heading(numbering:none,[Appendix #numbering("A",i+1)#if has(head) and head!=[Appendix]{[. #head]}])
      if i==0 and begin>0{cs.slice(0,begin).join()}
      cs.slice(if cuts.len()>0{begin+1}else{begin},stop).join()
    }
  }
  let backmatter()={
    if named{sect("Acknowledgements","acknowledgements");sect("Author note","author-note");sect("Author degrees","author-degree");sect("Present address details","present-address")}
    sect("Author contributions",if named{"author-contributions"}else{"author-contributions-blind"})
    sect("Funding",if named{"funding"}else{"funding-blind"})
    sect("Competing interests",if named{"conflicts"}else{"conflicts-blind"})
    sect("Ethical considerations",if named{"ethics"}else{"ethics-blind"})
    if named{sect("Consent to participate","consent-participate");sect("Consent for publication","consent-publication");sect("Permissions","permissions")}
    sect("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    sect("AI use disclosure",if named{"ai-declaration"}else{"anonymous-ai-declaration"})
  }
  if mode=="title"{title();author-block();abs();if named{if has(g("word_count")){block([Word count: #g("word_count")])}
      if available("conflicts"){sect("Competing interests","conflicts")}else if g("no_competing_interests",d:false){block([*Competing interests:* The author(s) declare none.])}
    }}
  else if mode=="cover"{if named{title();author-block();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");if available("supplement"){refs()}}
  else{
    title()
    if named{author-block();if has(g("word_count")){block([Word count: #g("word_count")])}}
    abs()
    capture({body-with-methods();s("tables");s("figures")},tables:mode!="complete",images:true)
    backmatter()
    sect("Notes","notes")
    refs()
    capture(appendices(),tables:mode!="complete",images:true)
    if mode!="complete"{deferred(table)}
    legends()
    sect("Accessibility descriptions","accessibility-descriptions")
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and (available("cover-letter") or available("response-to-reviewers")){pagebreak(weak:true);sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers")}
    }else{if available("supplement"){notice([Supplementary material is supplied as a separate supporting file.])}}
  }
}
