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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):it=>[#it.body. #h(.3em)]
  show heading.where(level:5):it=>[#it.body. #h(.3em)]
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,sticky:true,above:15.6pt,below:15.6pt)
  show heading.where(level:2):set align(left)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>context if it.kind in (table,image){
    block(width:100%,sticky:true,below:4pt,align(left,[#it.supplement#if it.numbering!=none {[ #it.counter.display(it.numbering)]}. #it.body]))
  }else{it}
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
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
  let title()=if has(meta.title){block(width:100%,sticky:true,below:15.6pt,align(center,strong(meta.title)))}
  let authors-page()={
    title()
    set par(first-line-indent:0pt)
    if named{
      let degrees=m("author_credentials").split(regex(";[ ]*"))
      let surnames=m("author_surnames").split(regex(";[ ]*"))
      align(center,people.enumerate().map(((i,a))=>[#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if has(a.at("orcid",default:"")){[ (ORCID #a.orcid)]}]).join([, ]))
      if orgs.len()>0{
        let affiliation-items=orgs.map(u=>{
          let names=people.enumerate().filter(((i,a))=>u in units(a)).map(((i,a))=>if has(surnames.at(i,default:"")){surnames.at(i)}else{a.name})
          [#u (#names.join(", ",last:" and "))]
        })
        block([*Authors' Affiliations:* #affiliation-items.join([; ])])
      }
      if corr.len()>0{
        let a=corr.first()
        block([*Corresponding Author:* #a.name#if units(a).len()>0{[, #units(a).join(", ")]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[ (#a.email)]}])
      }
      field([Funding],"funding")
      if has(s("conflicts")){field([Disclosure],"conflicts")}else if m("coi_status")=="none"{block([The authors declare no conflict of interest.])}
      field([Acknowledgments],"acknowledgements")
      if kind!="tip"{field([Author biography],"author-bio")}
      field([Author note],"author-note")
    }
  }
  let abstracts()={
    let research=kind in ("research","review")
    let pairs=if research{(("Background","abstract-background"),("Purpose","abstract-purpose"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))}else{(("Background","abstract-background"),("Problem","abstract-problem"),("Approach","abstract-approach"),("Outcomes","abstract-outcomes"),("Conclusions","abstract-conclusions"))}
    let unused=if research{(("Problem","abstract-problem"),("Approach","abstract-approach"),("Outcomes","abstract-outcomes"))}else{(("Purpose","abstract-purpose"),("Methods","abstract-methods"),("Results","abstract-results"))}
    if kind not in ("perspective","tip") or mode=="complete"{
      if has(s("abstract")) or (pairs+unused).any(p=>has(s(p.at(1)))){
        heading[Abstract]
        set par(first-line-indent:0pt)
        if has(s("abstract")){s("abstract");parbreak()}
        for (label,k) in pairs+unused{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
      }
      if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    }
  }
  let disclosures()={
    safe([Ethics approval],"ethics",level:2)
    safe([AI disclosure],"ai-declaration",level:2)
  }
  let raw-marker(t)={
    pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<jnr-display>])
    
  }
  let raw-block(c)=if has(c){
    for e in c.at("children",default:(c,)){
      if mode=="main" and e.func()==table{raw-marker(e)}else{e}
    }
  }
  let body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(e=>e.func()==heading and e.at("depth",default:1)==1 and e.body in ([Methods],[METHODS],[Materials and methods],[Materials and Methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,e) in items.enumerate(){if stop!=none and i==stop{disclosures()};if mode=="main" and e.func()==table{raw-marker(e)}else{e}}
    if stop==none{disclosures()}
  },levels:(4,5))
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading[References]
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"grid",entries:slots.bib_entries,hanging-indent:.5in,leading:15.6pt,entry-spacing:15.6pt)
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Supplemental Digital Content #n.pos().first()]}else{numbering("1.1",..n.pos())},supplement:[Supplemental Digital Content])
    set figure(numbering:"S1")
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
    for (i,r) in rows.enumerate(){
      if not captions and i>0{pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,sticky:true,below:6pt,[#r.supplement#if r.n!=none{[ #r.n]}. #r.title])}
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
  let supplement()={
    if has(s("appendix")){appendices()}
    if has(s("supplement")){heading[Supplemental Digital Content];s("supplement")}
  }
  if mode=="title"{authors-page()}
  else if mode in ("tables","figures"){
    heading(if mode=="tables"{[Tables]}else{[Figures]})
    capture(main-content(),source-only:true)
    deferred(if mode=="tables"{table}else{image})
    if mode=="tables"{field([Table legends],"table-legends")}else{field([Figure legends],"figure-legends")}
  }else if mode=="supplement"{title();supplement();refs()}
  else{
    if mode=="complete" and named and people.len()>0{authors-page();pagebreak(weak:true)}
    if mode=="main"{
      set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt)
      show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
      if kind=="tip"{title()}
      abstracts()
      capture(main-content())
      field([Conclusions],"conclusions")
      refs()
      if kind=="tip" and named and has(s("author-bio")){field([Author biography],"author-bio")}
    }else{
      title();abstracts();main-content();field([Conclusions],"conclusions");refs()
      if kind=="tip" and named and has(s("author-bio")){field([Author biography],"author-bio")}
      if not named{field([Conflicts of Interest],"conflicts-blind")}
      field([Table legends],"table-legends")
      field([Figure legends],"figure-legends")
      if has(s("appendix")) or has(s("supplement")){supplement()}
    }
  }
}
