#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let is-review=g("article_type",d:"article")=="book-review"
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:"1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#c.supplement#if n!=none{[ #n]}#if c.kind==table{[:]}else{[.]} #c.body])
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("bjes-note").step()
    context{
      let n=counter("bjes-note").get().first()
      [#super(link(label("bjes-note-"+str(n)),str(n)))#metadata((n:n,body:f.body))<bjes-note>]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  if is-review and has(g("reviewed_book")){block(width:100%,g("reviewed_book"))}
  if named and not is-review{
    set par(first-line-indent:0pt)
    if people.len()>0{
      block(width:100%,[By #people.map(a=>[
        #upper(a.name)#let affiliations=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
        #if affiliations.len()>0{[, #emph(affiliations.join(", "))]}
      ]).join([ and ])])
    }
    if has(g("social_handle")){block(width:100%,g("social_handle"))}
    let corr=people.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=people.position(a=>has(a.at("email",default:"")))}
    if corr!=none{
      let a=people.at(corr)
      block(width:100%,[*Correspondence:* #a.name])
      for u in a.at("affiliation_list",default:()){block(u.name)}
      for v in (a.at("address",default:""),a.at("email",default:"")){if has(v){block(v)}}
    }
  }
  if not is-review or g("document_part",d:"submission")=="complete"{
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }else if present("abstract") or meta.keywords_list.len()>0{
    block(width:100%,[Book reviews are submitted without an abstract or keywords. Any supplied abstract and keywords are retained in the complete copy.])
  }
  s("body");s("figures");s("tables")
  if named{section("Acknowledgments","acknowledgements")}
  let conflict=if named{"conflicts"}else{"conflicts-blind"}
  if present(conflict){section("Disclosure statement",conflict)}
  else if g("no_conflicts",d:false){
    heading(numbering:none,[Disclosure statement])
    [No potential conflict of interest was reported by the author(s).]
  }
  if named{section("Funding","funding")}
  section("Data availability statement",if named{"data-availability"}else{"data-availability-blind"})
  let ai-key=if named{"ai-declaration"}else{"ai-declaration-blind"}
  if present(ai-key){section("Declaration of generative AI use",ai-key)}
  else if g("ai_not_used",d:false){
    heading(numbering:none,[Declaration of generative AI use])
    [The authors report generative AI was not used in their research or preparation of this manuscript.]
  }
  section("Supplemental data","supplement")
  if named and not is-review and people.any(a=>has(a.at("orcid",default:""))){
    heading(numbering:none,[ORCID])
    for a in people{if has(a.at("orcid",default:"")){block(width:100%,[#a.name #a.orcid])}}
  }
  context{
    let items=query(<bjes-note>).map(m=>m.value)
    if items.len()>0 or present("notes"){
      heading(numbering:none,[Notes])
      set par(first-line-indent:0pt)
      for x in items{block(width:100%,[#metadata(none)#label("bjes-note-"+str(x.n))#super(str(x.n)) #x.body])}
      if present("notes"){s("notes")}
    }
  }
  if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  if named and is-review{
    for a in people{
      grid(columns:(1fr,auto),column-gutter:8pt,
        [#if has(a.at("orcid",default:"")){[ORCID: #a.orcid];linebreak()}#if has(a.at("email",default:"")){a.email;linebreak()}#for u in a.at("affiliation_list",default:()){u.name;linebreak()}],
        upper(a.name))
    }
    if has(g("social_handle")){block(width:100%,g("social_handle"))}
  }
  if present("appendix"){{
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    counter(heading).update(0)
    s("appendix")
  }}
}
