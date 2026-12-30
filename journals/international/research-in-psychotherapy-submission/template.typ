#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong(h.body)))
  show heading.where(level:2):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(left,strong(h.body)))
  show heading.where(level:3):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(left,strong(emph(h.body))))
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let field(lab,k,required:false)=if has(safe(k)) or required{
    heading(level:1,numbering:none,lab)
    safe(k);parbreak()
  }
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let orgs=authors.map(units).flatten().dedup()
    block(align(center,authors.map(a=>{
      let ns=units(a).map(u=>str(orgs.position(v=>v==u)+1))
      [#a.name#if ns.len()>0{super(ns.join(","))}#if a.at("corresponding",default:false){super("*")}]
    }).join(", ")))
    for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
    for a in authors{
      if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
      for (k,lab) in (("present_address","Present address"),("address","Address"),("phone","Phone"),("orcid","ORCID"),("email","Email")){if has(a.at(k,default:"")) and not (k=="email" and a.at("corresponding",default:false)){block([#a.name — #lab: #a.at(k)])}}
    }
    for (lab,k) in (("Author note","author-note"),("Present address details","present-address"),("Correspondence","contact-details")){sect(lab,k)}
  }
  let firstpage()={
    if has(g("running_title")){block([*Running title:* #g("running_title")])}
    title()
    if named{identity()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    for (k,lab) in (("word_count","Word count"),("table_count","Tables"),("figure_count","Figures")){if has(g(k)){block([#lab: #g(k)])}}
    field("Acknowledgments","acknowledgements",required:true)
    field("Author contributions","author-contributions",required:true)
    field("Conflict of interest","conflicts",required:true)
    field("Funding","funding",required:true)
    field("Further information","further-information")
  }
  let secondpage()={
    pagebreak(weak:true)
    field("Ethical approval and consent to participate","ethics",required:true)
    let consent=if named{s("consent-participate")}else{s("consent-blind")}
    if has(consent){block(consent)}
    field("Consent for publication","consent-publication",required:true)
    field("Availability of data and material","data-availability",required:true)
    field("Declaration of generative artificial intelligence and AI-assisted technologies in the writing process","ai-declaration",required:true)
    if named{sect("Permissions","permissions")}
  }
  let abs()=if available("abstract"){heading(numbering:none)[Abstract];set par(first-line-indent:0pt);s("abstract")}
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<ripp-inline-note>).any(m=>m.value==e.note.location()) and not query(<smh-table-note>).any(m=>m.value.origin==e.note.location()){e}}
  let inline-notes(f)=context{pdf.artifact([#metadata(f.location())<ripp-inline-note>]);[ (#f.body)]}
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Table #n about here — table appears after the references.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n about here — figure appears after the references.]))}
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
        body
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if kind==image and mode!="figures" and (rows.len()>0 or available("figure-legends")){
      if break-first{pagebreak(weak:true)}
      heading(numbering:none)[Figure titles and notes]
      for r in rows{if r.n!=none{block([#strong([#r.supplement #r.n]) #emph(r.title)])};if r.translated!=none{block(r.translated)};if r.note!=none{block(r.note)};if r.footnotes!=none{r.footnotes}}
      sect("Figure legends","figure-legends")
    }
    for (i,r) in rows.enumerate(){
      if break-first or kind==image or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:8pt,sticky:true,strong([#r.supplement #r.n]))
        if kind==table and r.title!=none{block(width:100%,below:8pt,sticky:true,emph(r.title))}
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
      }else{align(center,r.body)}
      if kind==table{
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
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
        show heading.where(level:1):h=>if not export{
          block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        }
        if cuts.len()==0 and not export{heading(level:1,[Appendix])}
        flow(if export{remove-text-notes(pieces.slice(start,stop).join())}else{pieces.slice(start,stop).join()})
      }
    }
  }
  if mode=="title"{firstpage();secondpage()}
  else if mode=="cover"{if named{firstpage();secondpage();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");if available("supplement"){refs()}}
  else{
    firstpage();secondpage()
    if available("abstract") or available("body"){pagebreak(weak:true)}
    abs()
    {
      show footnote:inline-notes
      capture({
        let body=s("body")
        let pieces=if has(body){body.at("children",default:(body,))}else{()}
        let i=pieces.position(e=>e.func()==heading and e.at("depth",default:1)==1 and e.body in ([Method],[Methods],[Materials and Methods],[Materials and methods],[Methodology]))
        if i!=none and has(safe("ethics")){flow(pieces.slice(0,i+1).join());heading(level:2,numbering:none)[Ethical approval];safe("ethics");parbreak();flow(pieces.slice(i+1).join())}else{flow(body)}
        s("tables");s("figures")
      })
    }
    if available("notes"){sect("Additional notes","notes")}
    refs()
    deferred(table)
    deferred(image)
    if available("appendix"){show footnote:inline-notes;pagebreak(weak:true);appendix()}
    if mode=="complete"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){notice([Supplementary material is supplied as a separate supporting file.])}
    }
  }
}
