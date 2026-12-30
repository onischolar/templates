#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(x:2em))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript","supplement")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1.5in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:14.3pt,spacing:14.3pt,justify:false)
  set heading(numbering:if g("numbered_headings")==true{"1.1"}else{none})
  show heading:set align(left)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:14.3pt,below:14.3pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:14.3pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show quote.where(block:true):set text(size:11pt)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title(star:false)=if has(meta.title){block(width:100%,below:14.3pt,sticky:true,align(left,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.sorted().join(", ")])}
  let author-block()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if not a.at("corresponding",default:false){for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:""))){if has(v){block([#label: #v])}}}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
  }
  let declarations()=if named{
    sect("Author note","author-note")
    sect("Present address details","present-address")
    sect("Author contributions","author-contributions")
    sect("Ethical considerations","ethics")
    if available("conflicts"){sect("Competing interests","conflicts")}else if g("conflict_status")=="none"{block([Competing interests: The author(s) declare none.])}
    sect("Acknowledgements","acknowledgements")
    for (label,k) in (("Funding","funding"),("Data availability","data-availability")){sect(label,k)}
  }
  let titlepage()={
    title()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    author-block()
    if named{
      for a in authors.filter(x=>x.at("corresponding",default:false)){
        block([Corresponding author: #a.name #for (lab,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:""))){if has(v){[; #lab: #v]}}])
      }
    }
    declarations()
  }
  let abs-keys=("abstract",)
  let abs()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract")}
    sect("Practitioner points","practitioner-points")
    keys()
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){x}
  set footnote.entry(gap:14.3pt)
  show footnote.entry:set text(size:11pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  show footnote.entry:e=>context{if not query(<smh-table-note>).any(m=>m.value.origin==e.note.location()){e}}
  let ethics-body()={
    let suffix=if named{""}else{"-blind"}
    sect("AI use in research",if named{"ai-declaration"}else{"ai-declaration-blind"})
    for (label,k) in (("Ethics approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication")){
      let key=if named{k}else{if k=="consent-participate"{"consent-blind"}else{k+"-blind"}}
      if available(key){block([#strong(label): #s(key)])}
    }
  }
  let body-content()={
    let body=s("body")
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let first=parts.position(h=>h.func()==heading and number-text(h.body).match(regex("(?i)^(methods?|methodology|materials and methods|research methods?)$"))!=none)
    if first!=none{
      let depth=parts.at(first).at("depth",default:1)
      let rest=parts.slice(first+1)
      let e=rest.position(h=>h.func()==heading and h.at("depth",default:1)<=depth)
      let stop=if e==none{parts.len()}else{first+1+e}
      oni-run-in-headings(parts.slice(0,stop).join(),levels:(4,))
      ethics-body()
      oni-run-in-headings(parts.slice(stop).join(),levels:(4,))
    }else{oni-run-in-headings(body,levels:(4,));ethics-body()}
  }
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
        let legend=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(a=>has(a) and (legend==none or a.replace(regex("[[:space:]]+")," ")!=number-text(legend).replace(regex("[[:space:]]+")," "))).dedup()
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{none}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n#if legend!=none{[: #legend]}. Supplied separately.]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n is supplied separately; see its legend at the end of the manuscript.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table is supplied separately.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        set heading(bookmarked:false)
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
  let deferred(kind,break-first:true,legends-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first and (kind==table or i==0){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:8pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:8pt,sticky:true,emph(r.title))}
      }
      if kind==table{
        let note-counter=counter("smh-table-note")
        note-counter.update(0)
        {
          show footnote:f=>context{
            note-counter.step()
            context{let n=note-counter.get().first();[#metadata((table:i,index:n,body:f.body,origin:f.location()))<smh-table-note>#super(numbering("a",n))]}
          }
          block(width:100%,breakable:true,r.body)
        }
        context{for n in query(<smh-table-note>).map(x=>x.value).filter(n=>n.table==i){block(width:100%,[#super(numbering("a",n.index)) #n.body])}}
      }else if not legends-only{align(center,r.body)}
      if kind==image{
        let alt=r.alt
        block([Alt text: #if has(alt) and alt not in ("Figure",[Figure]){alt}else{[Please add a description of this figure for readers who cannot see it.]}])
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let remove-text-notes(x)=if has(x){if x.has("children"){x.children.filter(z=>z.func()!=footnote).join()}else if x.func()!=footnote{x}}
  let appendix(export:false)=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        counter(heading).update(0)
        show heading.where(level:1):set align(center)
        show heading.where(level:1):set block(above:24pt,below:14.3pt,sticky:true)
        if export{show heading:set heading(bookmarked:false)}
        if cuts.len()==0 and not export{heading(level:1,[Appendix])}
        flow(if export{remove-text-notes(pieces.slice(start,stop).join())}else{pieces.slice(start,stop).join()})
      }
    }
  }
  if mode=="title"{set page(numbering:none);titlepage()}
  else if mode=="references"{refs()}
  else if mode=="cover"{set page(numbering:none);if named{title();author-block();sect("Cover letter","cover-letter");sect("AI declaration","ai-declaration")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption");if named{sect("Permissions","permissions")};if available("supplement"){refs()}}
  else if mode in ("figures","tables"){
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({s("body");s("tables");s("figures");appendix(export:true)},source-only:true,tables:mode=="tables",images:mode=="figures")
    if mode=="tables"{deferred(table,break-first:true)}else{deferred(image,break-first:false);sect("Figure legends","figure-legends")}
  }
  else{
    if named{{set page(numbering:none);titlepage();counter(page).update(0)};pagebreak(weak:true)}
    set par.line(numbering:if g("line_numbers")==true and mode=="manuscript"{"1"}else{none},numbering-scope:"document",number-margin:left,number-clearance:12pt)
    title();abs()
    capture({body-content();s("tables");s("figures");if available("appendix"){appendix()}})
    sect("Notes","notes")
    if named{sect("Acknowledgements","acknowledgements");sect("Funding","funding");sect("Declaration of interest","conflicts")}
    else{
      for (lab,k) in (("Declaration of conflicting interest","conflicts-blind"),("Funding statement","funding-blind"),("Data availability","data-availability-blind")){sect(lab,k)}
    }
    if mode=="complete"{deferred(table)}
    else{context{if query(<submission-art>).any(m=>m.value.kind==table){notice([Tables are supplied as separate files.])}}}
    context{if query(<submission-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure legends]}}
    deferred(image,break-first:false,legends-only:mode!="complete")
    if available("figure-legends"){s("figure-legends");parbreak()}
    sect("Data and software references","data-references")
    refs()
    if mode=="complete"{
      if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
      if named{sect("Permissions","permissions")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("supplement") or available("supplementary-caption") or (named and available("permissions")){notice([Supporting material and any permissions are supplied separately.])}
    }
  }
}
