#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],[ ],())
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_part",d:"main")
  let kind=m("article_type",d:"research")
  let fs=if m("body_font_size",d:"12")=="11"{11pt}else{12pt}
  let leading=1.3*fs
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let authors=people.map(a=>a.name)
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let corr=people.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{let first=people.find(a=>has(a.at("email",default:"")));if first!=none{corr=(first,)}}
  set document(title:meta.title,author:authors)
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:fs,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:.5in,leading:leading,spacing:leading,justify:false)
  set heading(numbering:none)
  show heading:set text(size:fs,weight:"bold")
  show heading.where(level:1):set block(width:100%,sticky:true,above:leading,below:leading)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5)):h=>emph([#h.body. ])
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>context if it.kind in (table,image){
    block(width:100%,sticky:true,below:4pt,align(left,[#it.supplement #it.counter.display(it.numbering). #it.body]))
  }else{it}
  set table(align:center+horizon,inset:4pt,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:leading,spacing:leading)
  set footnote.entry(gap:leading)
  show footnote.entry:set text(size:fs)
  show footnote.entry:set par(leading:leading,spacing:leading)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("tables","figures")
  show footnote.entry:e=>context{if mode not in ("tables","figures") and not query(<jnr-table-note>).any(x=>x.value.loc==e.note.location()) {e}}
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
  let title()=if has(meta.title){block(width:100%,sticky:true,below:leading,align(center,strong([#meta.title])))}
  let authors-page()={
    title()
    set par(first-line-indent:0pt)
    if named{
      let degrees=m("author_credentials").split(regex(";[ ]*"))
      align(center,people.enumerate().map(((i,a))=>[#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ]))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in people{block([#a.name#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("email",default:"")){[, #a.email]}])}
      for a in corr{
        block([*Correspondence:* #a.name])
        for (label,v) in (([Address],a.at("address",default:"")),([Telephone],a.at("phone",default:"")),([Email],a.at("email",default:""))){if has(v){block([#label: #v])}}
      }
      field([Authorship details],"author-note")
      heading[Conflicts of Interest and Source of Funding:]
      if has(s("conflicts")){s("conflicts")}else if m("coi_status")=="none"{[None declared.]}
      if has(s("funding")){s("funding")}
      field([Author contributions],"author-contributions")
      field([Prior presentation],"prior-presentation")
      field([Credits and disclaimers],"disclaimers")
    }
  }
  let abstracts()={
    let pairs=if kind=="case"{(("Background and Purpose","abstract-background"),("Case Description","abstract-case"),("Intervention","abstract-intervention"),("Outcomes","abstract-outcomes"),("Discussion","abstract-discussion"))}else{(("Background and Purpose","abstract-background"),("Methods","abstract-methods"),("Results and Discussion","abstract-results"),("Conclusions","abstract-conclusions"))}
    let other=if kind=="case"{(("Methods","abstract-methods"),("Results and Discussion","abstract-results"),("Conclusions","abstract-conclusions"))}else{(("Case Description","abstract-case"),("Intervention","abstract-intervention"),("Outcomes","abstract-outcomes"),("Discussion","abstract-discussion"))}
    if has(s("abstract")) or (pairs+other).any(p=>has(s(p.at(1)))){
      heading[Abstract]
      set par(first-line-indent:0pt)
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in pairs+other{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Key words:* #meta.keywords_list.join("; ")])}
  }
  let disclosures()={
    safe([Ethics approval],"ethics",level:2)
    safe([AI disclosure],"ai-declaration",level:2)
  }
  let raw-marker(t)={
    pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<jnr-display>])
    block(width:100%,above:6pt,below:6pt,[Table about here])
  }
  let raw-block(c)=if has(c){
    for e in c.at("children",default:(c,)){
      if mode in ("main","complete") and e.func()==table{raw-marker(e)}else{e}
    }
  }
  let body()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(e=>e.func()==heading and e.at("depth",default:1)==1 and e.body in ([Methods],[METHODS],[Materials and methods],[Materials and Methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let emit(seq)=oni-run-in-headings(seq.map(e=>if mode in ("main","complete") and e.func()==table{raw-marker(e)}else{e}).join(),levels:(2,3,4,5))
    if mi==none{emit(items);disclosures()}else{
      let end=if stop==none{items.len()}else{stop}
      emit(items.slice(0,end))
      oni-run-in-headings(disclosures(),levels:(2,3,4,5))
      emit(items.slice(end))
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading[References]
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,hanging-indent:.5in,leading:leading,entry-spacing:leading)
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,above:leading,below:leading,align(center,strong([Appendix #counter(heading).display(h.numbering) #h.body])))
    set figure(numbering:n=>[A#n])
    s("appendix")
  }
  let main-content()={body();s("figures");raw-block(s("tables"))}
  let capture(c,source-only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<jnr-display>])
        if not source-only{block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #n about here]))}
      }else if not source-only{f}
    }
    if not source-only{
      show table:none
      c
    }else{
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<jnr-display>])
      set heading(outlined:false,bookmarked:false)
      show text:none
      show raw:none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jnr-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      c
    }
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
      else if k==table{caption;table-body(r.body)}
      else{
        set figure(supplement:r.supplement,numbering:if r.n==none{none}else{_=>r.n},alt:if has(r.alt){r.alt}else{"Figure "+str(r.n)})
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if has(r.translated){block(r.translated)}
      if has(r.note){block(r.note)}
      if has(r.footnotes){r.footnotes}
    }
  }
  let supplement()=if has(s("supplement")){heading[Supplemental Digital Content];s("supplement")}
  if mode=="title"{authors-page()}
  else if mode=="clinical-implications"{field([Clinical Implications],"clinical-implications")}
  else if mode=="figures"{
    heading[Figures]
    capture(main-content(),source-only:true)
    deferred(image)
  }else if mode=="supplement"{title();supplement();refs()}
  else{
    authors-page()
    if has(meta.title) or people.len()>0{pagebreak(weak:true)}
    set page(numbering:"1",number-align:bottom+center)
    set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if mode=="main"
    show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
    abstracts()
    if has(s("abstract")) or has(s("abstract-background")){pagebreak(weak:true)}
    field([Clinical Implications],"clinical-implications")
    capture(main-content())
    safe([Data availability],"data-availability",level:2)
    if named{field([Acknowledgments],"acknowledgements")}
    set par.line(numbering:none)
    refs()
    if has(s("appendix")){pagebreak(weak:true);appendices()}
    context if query(<jnr-display>).map(q=>q.value).any(r=>r.kind==table) or query(selector(table).before(here())).len()>0 or has(s("table-legends")){
      pagebreak(weak:true)
      heading[Tables]
      deferred(table);field([Table legends],"table-legends")
    }
    context if query(<jnr-display>).map(q=>q.value).any(r=>r.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading[Figure Legends]
      deferred(image,captions:true)
      if has(s("figure-legends")){s("figure-legends")}
      if mode=="complete"{pagebreak(weak:true);deferred(image)}
    }
    if has(s("supplement")){if mode=="complete"{supplement()}else{block([Supplemental Digital Content is supplied separately.])}}
  }
}
