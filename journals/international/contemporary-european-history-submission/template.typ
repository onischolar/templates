#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover", "manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1.25in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):h=>block(width:100%,above:25.6pt,below:15.6pt,sticky:true,align(left,strong(h.body)))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):h=>emph([#h.body. ])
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
  let title(note:none)=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,[#strong(meta.title)#if note!=none{note}]))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#label: #v])}}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
  }
  let declarations()=if named{

    sect("Present address details","present-address")
    sect("Author contributions","author-contributions")
    if ("ethics","consent-participate","consent-publication","conflicts","funding","data-availability").any(available){heading(numbering:none)[Statements and Declarations]}
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Data availability","data-availability")) {
      if available(k){heading(level:2,numbering:none,label);s(k);parbreak()}
    }
    sect("Permissions","permissions")

  }
  let titlepage()={
    let nt=if named and ("acknowledgements","author-note","ai-declaration").any(available){footnote(numbering:_=>"",{
      if available("author-note"){s("author-note");parbreak()}
      if available("acknowledgements"){s("acknowledgements");parbreak()};if available("ai-declaration"){s("ai-declaration")}
    })}else{none}
    title(note:nt)
    author-block()
    if has(g("word_count")){block([Word count: #g("word_count")])};if has(g("running_head")){block([Short title: #g("running_head")])}
    sect("Contact details","contact-details")
    declarations()
    sect("Funding","funding")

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
  let refs()=if available("bib_manual"){pagebreak(weak:true);heading(numbering:none)[References];s("bib_manual")}
  let flow(x)=if has(x){oni-run-in-headings(x,levels:(3,4,5))}
  let endnote-counter=counter("submission-endnote")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      pagebreak(weak:true)
      heading(numbering:none)[Endnotes]
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      for e in entries {block(width:100%,breakable:true,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
      if available("notes"){s("notes")}
    }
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
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — table supplied separately.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — figure supplied separately.]))}
        }
      }else if not source-only{f}else{pdf.artifact([])}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table supplied separately.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        set heading(outlined:false,bookmarked:false)
        show heading:none
        show image:none
        show ref:none
        set math.equation(alt:"Equation")
        show math.equation:e=>pdf.artifact([])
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
    let selection=calc.max(0,int(calc.floor(g("display_index",d:0))))
    let selected=if selection==0{rows}else{rows.filter(r=>number-text(r.n)==str(selection))}
    for (i,r) in (if mode in ("figures","tables"){selected}else{rows}).enumerate(){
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
      {
        show heading.where(level:1):h=>if not export{
          block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([Appendix#if cuts.len()>1{[ #letter]}#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        }
        if cuts.len()==0 and not export{heading(level:1,[Appendix])}
        flow(if export{remove-text-notes(pieces.slice(start,stop).join())}else{pieces.slice(start,stop).join()})
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{title();sect("Cover letter","cover-letter");sect("Writing assistance disclosure","ai-declaration")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");if available("supplement"){refs()}}
  else if mode=="abstract"{title();abs()}
  else if mode=="biography"{if not meta.is_blind{title();sect("Author biography","author-biography")}}
  else if mode in ("figures","tables"){
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({s("body");s("tables");s("figures");appendix(export:true)},source-only:true,tables:mode=="tables",images:mode=="figures")
    if mode=="figures"{deferred(image,break-first:false)}else{deferred(table,break-first:false)}
  }
  else{
    if named{titlepage();if available("body") or abs-keys.any(available){pagebreak(weak:true)}}
    if abs-keys.any(available) or meta.keywords_list.len()>0{title();abs();if available("body"){pagebreak(weak:true)}}
    title()
    {
      show footnote:it=>context{
        endnote-counter.step()
        context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
      }
      if mode=="complete"{
        show figure.where(kind:image):f=>{f;let pieces=graphic-alt(f.body).filter(has);let desc=if pieces.len()>0{pieces.join("; ")}else{f.at("alt",default:none)};let ct=if f.caption==none{none}else{f.caption.body};block(width:100%,[#strong[Alt text:] #if has(desc) and number-text(desc)!=number-text(ct){desc}else{[A meaningful image description is needed.]}])}
        flow(s("body"));s("tables");s("figures");appendix()
      }else{capture({flow(s("body"));s("tables");s("figures");appendix()})}
    }
    sect("AI use disclosure","anonymous-ai-declaration");if not named{sect("Ethical considerations","ethics-blind")};sect("Data availability statement","data-availability-blind")
    endnotes()
    refs()


    if mode=="complete"{
      if named and available("author-biography"){pagebreak(weak:true);sect("Author biography","author-biography")}
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and available("cover-letter"){pagebreak(weak:true);sect("Cover letter","cover-letter")}
    }else{
      if available("supplement"){notice([Supplementary material is supplied as a separate supporting file.])}
    }
  }
}
