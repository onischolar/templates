#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let m(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=m("document_part",d:"manuscript")
  let lb=m("target_journal",d:"brm")=="lb"
  let final=m("submission_stage",d:"initial")=="final"
  let main=mode in ("manuscript","complete")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"US")
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption:f=>context block(width:100%,sticky:true,align(left,[#strong[#f.supplement #f.counter.display(f.numbering)]#linebreak()#emph(f.body)]))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if final and main
  let table-body(body)=context{
    let start=here()
    counter("brm-table-note").update(0)
    {
      show footnote:f=>{
        counter("brm-table-note").step()
        context{let mark=numbering("a",counter("brm-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<brm-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<brm-table-note>).after(start).before(here()))
      for q in ns{block(width:100%,above:4pt,[#super(q.value.mark) #q.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{
    if not (final and main) and not query(<brm-table-note>).any(q=>q.value.loc==e.note.location()){e}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if has(p.note){block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let title()=if has(meta.title){block(width:100%,sticky:true,below:15.6pt,align(center,strong(meta.title)))}
  let section(label,k,level:1)=if has(s(k)){heading(level:level,numbering:none,label);s(k);parbreak()}
  let safe(k)=if named and has(s(k)){s(k)}else{s(k+"-blind")}
  let show-safe(label,k,level:1)=if has(safe(k)){heading(level:level,numbering:none,label);safe(k);parbreak()}
  let author-page()={
    title()
    if named{
      set par(first-line-indent:0pt)
      let corr=people.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let a=people.find(a=>has(a.at("email",default:"")));if a!=none{corr=(a,)}}
      for a in people{
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
        block(width:100%,align(center,strong(a.name)))
        if units.len()>0{block(width:100%,align(center,units.join("; ")))}
        if corr.contains(a){
          let details=("address","phone","email").map(k=>a.at(k,default:"")).filter(has)
          if details.len()>0{block(width:100%,align(center,[Corresponding author: #details.join("; ")]))}
        }
      }
      section([Contact details],"contact-details")
      if lb{
        if ("author-note","funding","conflicts","author-contributions").any(k=>has(s(k))){
          heading[Author Note]
          if has(s("author-note")){s("author-note");parbreak()}
          for (label,k) in (([Funding],"funding"),([Conflicts of interest],"conflicts"),([Author contributions],"author-contributions")){
            if has(s(k)){block(width:100%,[#strong(label): #s(k)])}
          }
        }
        section([Acknowledgments],"acknowledgements")
      }
    }
  }
  let abstract()={
    {set par(first-line-indent:0pt);section([Abstract],"abstract")}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let declarations()={
    heading(level:if lb{1}else{2})[Declarations]
    for (label,k) in (([Funding],"funding"),([Conflicts of interest/Competing interests],"conflicts"),([Ethics approval],"ethics"),([Consent to participate],"consent"),([Consent for publication],"consent-publication"),([Availability of data and materials],"data-availability"),([Code availability],"code-availability")){
      heading(level:if lb{2}else{3},numbering:none,label)
      if has(safe(k)){safe(k)}else{[Not applicable]}
      parbreak()
    }
    show-safe([Authors’ contributions],"author-contributions",level:if lb{2}else{3})
  }
  let author-note()={
    heading[Author Note]
    if named and has(s("author-note")){s("author-note");parbreak()}
    if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
  }
  let refs()=if has(s("bib_manual")) or has(s("bibliography")) {
    pagebreak(weak:true)
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let body(c)=if has(c){oni-run-in-headings(c,levels:(4,5))}
  let appendices()=if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong([Appendix #counter(heading).display(h.numbering)#linebreak()#h.body])))
    }
    set figure(numbering:n=>numbering("A",counter(heading).get().first())+str(n))
    body(s("appendix"))
  }
  let capture(c)={
    show figure:f=>context if f.kind in (image,table){
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},alt:f.at("alt",default:none)))<brm-art>])
    }else{f}
    show table:t=>context{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,alt:none))<brm-art>])}
    c
  }
  let deferred(k)=context{
    for r in query(<brm-art>).map(q=>q.value).filter(r=>r.kind==k){
      pagebreak(weak:true)
      if r.n==none and r.title==none and k==table{table-body(r.body)}
      else{
        if k==table{
          if r.n!=none{block(width:100%,sticky:true,[#strong[Table #r.n]#linebreak()#emph(r.title)])}
          table-body(r.body)
        }else{
          set figure(numbering:if r.n==none{none}else{_=>r.n},alt:r.alt)
          oni-figure(r.body,kind:image,caption:r.title)
        }
        if has(r.translated){block(r.translated)}
        if has(r.note){block(width:100%,above:4pt,r.note)}
      }
    }
  }
  let final-notes()=context{
    let ns=query(footnote.entry).map(e=>e.note).filter(f=>not query(<brm-table-note>).any(q=>q.value.loc==f.location()))
    if ns.len()>0 or has(s("notes")){
      pagebreak(weak:true);heading[Footnotes]
      for f in ns{block(width:100%,[#super(numbering(f.numbering,..counter(footnote).at(f.location()))) #f.body])}
      if has(s("notes")){s("notes")}
    }
  }
  let sup()=if has(s("supplement")){heading[Supplementary material];body(s("supplement"))}
  let text-flow()={body(s("body"));s("figures");s("tables");section([Figure captions],"figure-legends");section([Table captions],"table-legends")}
  if mode=="title"{author-page()}
  else if mode=="supplement"{title();sup();refs()}
  else{
    if has(meta.title) or people.len()>0{author-page();pagebreak(weak:true)}
    if has(s("abstract")) or meta.keywords_list.len()>0{abstract();pagebreak(weak:true);title()}
    if final{capture(text-flow())}else{text-flow()}
    show-safe([AI use declaration],"ai-declaration")
    if not lb{author-note()}
    declarations()
    if has(safe("open-practices")){show-safe([Open Practices Statement],"open-practices")}else{heading[Open Practices Statement]}
    refs()
    if final{final-notes();deferred(table);deferred(image)}else{section([Notes],"notes")}
    appendices()
    if mode=="complete"{sup()}else if has(s("supplement")){block([Supplementary material is supplied separately.])}
  }
}
