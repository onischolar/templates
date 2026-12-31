#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],[ ],())
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_part",d:"complete")
  let kind=m("article_type",d:"research")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let authors=people.map(a=>a.name)
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let corr=people.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{let first=people.find(a=>has(a.at("email",default:"")));if first!=none{corr=(first,)}}
  set document(title:meta.title,author:authors)
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em,lang:"en")
  set par(first-line-indent:(amount:.5in,all:true),leading:5pt,spacing:5pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#it.body. #h(.3em)]
  show heading.where(level:5):it=>[#it.body. #h(.3em)]
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,sticky:true,above:5pt,below:5pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>context if it.kind in (table,image){
    block(width:100%,sticky:true,below:4pt,align(left,[#it.supplement #it.counter.display(it.numbering). #it.body]))
  }else{it}
  set table(align:left+top,inset:4pt)
  show table.cell:it=>{show strong: x=>x.body;set text(weight:"regular");it}
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(gap:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt)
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
  let title()=if has(meta.title){block(width:100%,sticky:true,below:5pt,align(center,strong([#meta.title])))}
  let authors-page()={
    title()
    set par(first-line-indent:0pt)
    if named{
      align(center,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if has(a.at("orcid",default:"")){[ (ORCID #a.orcid)]}]).join([, ],last:[ and ]))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in corr{
        block([*Correspondence:* #a.name])
        for (l,v) in (([Telephone],a.at("phone",default:"")),([Email],a.at("email",default:""))){if has(v){block([#l: #v])}}
      }
      field([Author note],"author-note")
      if has(s("title-note")){s("title-note")}
    }
  }
  let abstracts()={
    let pairs=(("Purpose","abstract-purpose"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions"))
    if has(s("abstract")) or pairs.any(p=>has(s(p.at(1)))){
      if kind!="letter" or mode=="complete"{
        heading[Abstract]
        if kind=="research"{
          if has(s("abstract")){s("abstract");parbreak()}
          for (label,k) in pairs{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
        }else{
          let material=(s("abstract"),)+pairs.map(p=>s(p.at(1)))
          material.filter(has).join([ ])
          parbreak()
        }
      }
    }
    if has(s("trial-registration")){block([*Trial registration number:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let declarations()={
    if named{field([Acknowledgements],"acknowledgements");field([Disclaimers],"disclaimers")}
    if named and (has(s("funding")) or m("funding_status")=="none"){
      heading[Funding]
      if has(s("funding")){s("funding")}else{[This research received no specific grant from any funding agency in the public, commercial or not-for-profit sectors.]}
    }
    if named{field([Author Contribution],"author-contributions")}
    safe([Data Availability],"data-availability")
    if has(s(if named{"code-availability"}else{"code-availability-blind"})) or m("code_status")=="none"{
      heading[Code Availability]
      if has(s(if named{"code-availability"}else{"code-availability-blind"})){s(if named{"code-availability"}else{"code-availability-blind"})}else{[Not Applicable]}
    }
    if has(s(if named{"conflicts"}else{"conflicts-blind"})){safe([Competing Interests],"conflicts")}
    else if m("coi_status")=="none"{heading[Competing Interests];[None declared.]}

    if has(s(if named{"ai-declaration"}else{"ai-declaration-blind"})) or m("ai_status")=="none"{
      heading[Artificial Intelligence]
      if has(s(if named{"ai-declaration"}else{"ai-declaration-blind"})){s(if named{"ai-declaration"}else{"ai-declaration-blind"})}else{[No AI tools were used in manuscript preparation or research.]}
    }
    safe([Ethics Approval],"ethics")
  }
  let disclosures()={
    safe([Ethics approval],"ethics",level:2)
    safe([AI use in Methods],"ai-methods",level:2)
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
  },levels:(4,5))
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading[References]
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,hanging-indent:.5in,leading:5pt,entry-spacing:5pt)
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,above:5pt,below:5pt,align(center,strong([Appendix #counter(heading).display(h.numbering) #h.body])))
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
  else if mode=="figures"{
    heading[Figures]
    capture(main-content(),source-only:true)
    deferred(image)
  }else if mode=="supplement"{title();supplement();refs()}
  else{
    set page(numbering:"1",number-align:bottom+right)
    set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if mode=="main"
    show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
    authors-page();abstracts()
    capture(main-content())
    declarations()
    refs()
    if has(s("appendix")){pagebreak(weak:true);appendices()}
    context if query(<jnr-display>).map(q=>q.value).any(r=>r.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      heading[Figure Titles and Legends]
      deferred(image,captions:true)
      if has(s("figure-legends")){s("figure-legends")}
    }
    set par.line(numbering:none)
    context if query(<jnr-display>).map(q=>q.value).any(r=>r.kind==table) or query(selector(table).before(here())).len()>0 or has(s("table-legends")){
      pagebreak(weak:true)
      heading[Tables]
      deferred(table);field([Table legends],"table-legends")
    }
    if mode=="complete"{context if query(<jnr-display>).map(q=>q.value).any(r=>r.kind==image){pagebreak(weak:true);deferred(image)}}
    if has(s("supplement")){if mode=="complete"{supplement()}else{block([Supplemental material is supplied separately.])}}
  }
}
