#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],[ ],())
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_part",d:"complete")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let authors=people.map(a=>a.name)
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let corr=people.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{let first=people.find(a=>has(a.at("email",default:"")));if first!=none{corr=(first,)}}
  set document(title:meta.title,author:authors)
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  set page(paper:"us-letter",margin:1in,numbering:none,header:context{
    set text(size:10pt)
    set par(first-line-indent:0pt)
    block(width:100%,align(right,counter(page).display("1")))
    if has(m("running_title")){block(width:100%,align(left,[Running head: #upper(m("running_title"))]))}
  })
  set text(font:if m("font_family",d:"serif")=="sans"{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif},size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)):set block(width:100%,sticky:true,above:15.6pt,below:15.6pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):it=>[#emph(it.body). #h(.3em)]
  show heading.where(level:4):it=>[#emph(it.body). #h(.3em)]
  show heading.where(level:5):it=>[#emph(it.body). #h(.3em)]
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>context if it.kind in (table,image){
    block(width:100%,sticky:true,below:4pt,align(left,[#it.supplement #it.counter.display(it.numbering). #it.body]))
  }else{it}
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote:f=>[ (#f.body)]
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("tables","figures")
  show footnote.entry:none
  let table-body(body,after:none)=context{
    let start=here()
    counter("jnr-table-note").update(0)
    {
      show footnote:f=>{
        counter("jnr-table-note").step()
        context{
          let mark=numbering("a",counter("jnr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jnr-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context for q in query(selector(<jnr-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(q.value.mark) #q.value.body])}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{v(6pt,weak:true)+p.captions})
      if has(p.note){block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let field(label,k,level:1)=if has(s(k)){heading(level:level,numbering:none,label);s(k);parbreak()}
  let safe(label,k,level:1)=if named and has(s(k)){field(label,k,level:level)}else{field(label,k+"-blind",level:level)}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:15.6pt,align(center,strong([#meta.title])))}
  let authors-page()={
    title()
    set par(first-line-indent:0pt)
    if named{
      for a in people{
        align(center,strong(a.name))
        let details=units(a)+("email","phone","address").map(k=>a.at(k,default:"")).filter(has)
        if details.len()>0{align(center,details.join("; "))}
      }
      field([Author note],"author-note")
      field([Acknowledgments],"acknowledgements")
      field([Funding],"funding")
      field([Competing Interests],"conflicts")
      field([Author contributions],"author-contributions")
      if mode=="title"{field([Author biography],"author-bio")}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.sorted().join("; ")])}
  }
  let abstract()=field([Abstract],"abstract")
  let disclosures()={
    safe([Ethics approval],"ethics",level:2)
    safe([Consent],"consent",level:2)
    safe([AI disclosure],"ai-declaration",level:2)
  }
  let raw-marker(t)={
    pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<jnr-display>])
  }
  let raw-block(c)=if has(c){
    for e in c.at("children",default:(c,)){
      if mode in ("main","complete") and e.func()==table{raw-marker(e)}else{e}
    }
  }
  let body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(e=>e.func()==heading and e.at("depth",default:1)==1 and e.body in ([Methods],[METHODS],[Materials and methods],[Materials and Methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,e) in items.enumerate(){if mode in ("main","complete") and e.func()==table{raw-marker(e)}else{e};if mi!=none and i==mi{disclosures()}}
    if mi==none{disclosures()}
  },levels:(3,4,5))
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading[References]
    if has(s("bib_manual")){s("bib_manual")}
    show link:it=>it.body
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:.5in,leading:15.6pt,entry-spacing:15.6pt)
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      block(width:100%,sticky:true,above:15.6pt,below:15.6pt,align(center,strong([Appendix #counter(heading).display(h.numbering) #h.body])))
    }
    set figure(numbering:n=>numbering("A",counter(heading).get().first())+str(n))
    s("appendix")
  }
  let main-content()={body();s("figures");raw-block(s("tables"))}
  let capture(c)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<jnr-display>])
      }else{f}
    }
    show table:none
    c
  }
  let deferred(k,captions:false)=context{
    let rows=query(<jnr-display>).map(m=>m.value).filter(r=>r.kind==k)
    if k==table and mode in ("main","complete"){
      let known=rows.map(r=>r.body)
      let raw-tables=query(selector(table).before(here())).filter(t=>not known.contains(t))
      rows+=raw-tables.map(t=>(kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))
    }
    for (i,r) in rows.enumerate(){
      if not captions and i>0{pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,sticky:true,below:6pt,[#r.supplement #r.n. #r.title])}
      if captions{caption}
      else if k==table{if r.n!=none{block(width:100%,sticky:true,strong([Table #r.n]))};table-body(r.body)}
      else{
        set figure(supplement:r.supplement,numbering:if r.n==none{none}else{_=>r.n},alt:if has(r.alt){r.alt}else{"Figure "+str(r.n)})
        oni-figure(r.body,kind:image,caption:none)
      }
      if captions and has(r.translated){block(r.translated)}
      if (captions and k==image or not captions and k==table) and has(r.note){block(r.note)}
      if (captions and k==image or not captions and k==table) and has(r.footnotes){r.footnotes}
    }
  }
  let supplement()=if has(s("supplement")){heading[Supplementary material];set figure(numbering:"S1");s("supplement")}
  if mode=="title"{authors-page()}
  else if mode=="supplement"{title();supplement();refs()}
  else{
    if has(meta.title) or people.len()>0{authors-page();pagebreak(weak:true)}
    abstract()
    capture(main-content())
    safe([Data availability],"data-availability")
    if not named{field([Competing Interests],"conflicts-blind")}
    refs();field([Recommended Readings],"recommended-readings")
    if has(s("appendix")){pagebreak(weak:true);capture(appendices())}
    if named{field([Author biography],"author-bio")}
    if mode=="complete"{supplement()}
    else if has(s("supplement")){block([Supplementary material is supplied separately.])}
    context if query(<jnr-display>).map(q=>q.value).any(r=>r.kind==table) or query(selector(table).before(here())).len()>0 or has(s("table-legends")){
      pagebreak(weak:true);heading[Tables];deferred(table)
      pagebreak(weak:true);heading[Table Captions];deferred(table,captions:true)
      if has(s("table-legends")){s("table-legends")}
    }
    context if query(<jnr-display>).map(q=>q.value).any(r=>r.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true);heading[Figure Captions];deferred(image,captions:true)
      if has(s("figure-legends")){s("figure-legends")}
    }
    context if query(<jnr-display>).map(q=>q.value).any(r=>r.kind==image){
      set page(header:none,numbering:none)
      deferred(image)
    }
  }
}
