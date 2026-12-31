#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],[ ],())
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_part",d:"complete")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  let corr=people.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{let a=people.find(a=>has(a.at("email",default:"")));if a!=none{corr=(a,)}}
  set document(title:meta.title,author:people.map(a=>a.name))
  show:oni-academic-defaults
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:.5in,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,sticky:true,above:10pt,below:5pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):it=>[#it.body. #h(.3em)]
  show heading.where(level:5):it=>[#emph(it.body). #h(.3em)]
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>context if it.kind in (table,image){
    block(width:100%,sticky:true,below:3pt,align(left,[#strong([#it.supplement #it.counter.display(it.numbering)]) #it.body]))
  }else{it}
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:e=>context{if not query(<mal-table-note>).any(q=>q.value.loc==e.note.location()){e}}
  let table-body(body,after:none)=context{
    let start=here()
    counter("mal-table-note").update(0)
    {
      show footnote:f=>{
        counter("mal-table-note").step()
        context{
          let mark=numbering("a",counter("mal-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<mal-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context for q in query(selector(<mal-table-note>).after(start).before(here())){block(width:100%,above:3pt,[#super(q.value.mark) #q.value.body])}
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(4pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{v(4pt,weak:true)+p.captions})
      if has(p.note){block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let field(label,k,level:1)=if has(s(k)){heading(level:level,numbering:none,label);s(k);parbreak()}
  let safe(label,k,level:1)=if named and has(s(k)){field(label,k,level:level)}else{field(label,k+"-blind",level:level)}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:8pt,text(size:14pt,weight:"bold",meta.title))}
  let identity(ack:false)=if named{
    align(left,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if has(a.at("orcid",default:"")){[ (ORCID #a.orcid)]}]).join([, ]))
    for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
    for a in corr{block([*Corresponding author:* #a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(a.at("phone",default:"")){[, #a.phone]}])}
    field([Author note],"author-note")
    if has(s("title-note")){s("title-note")}
    if ack{field([Acknowledgments],"acknowledgements");field([Funding],"funding")}
    field([Author biography],"author-bio")
  }
  let declarations()={
    let pairs=(("Competing Interests","conflicts"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Code availability","code-availability"))
    let content=pairs.any(p=>has(s(if named{p.at(1)}else{p.at(1)+"-blind"})))
    if content or named and has(s("author-contributions")){
      heading[Statements and Declarations]
      for (l,k) in pairs{safe(l,k,level:2)}
      if named{field([Author contributions],"author-contributions",level:2)}
    }
  }
  let abstract()={
    field([Abstract],"abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading[References]
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:.5in,leading:15.6pt,entry-spacing:15.6pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,above:10pt,below:5pt,strong([Appendix #counter(heading).display(h.numbering) #h.body]))
    // The journal explicitly continues main-text figure numbering in print appendices.
    oni-run-in-headings(s("appendix"),levels:(4,5))
  }
  let supp()=if has(s("supplement")){
    heading[Supplementary Information]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    s("supplement")
  }
  let synopsis()={
    heading[Manuscript Synopsis]
    let parts=(("1. Problem/Innovation Studied","synopsis-problem"),("2. Importance for Educational Technologies","synopsis-importance"),("3. Key Findings","synopsis-findings"),("4. Implications","synopsis-implications"))
    for (l,k) in parts{heading(level:2,l);if has(s(k)){s(k);parbreak()}}
    if named{
      heading(level:2)[5. Recommended Reviewers]
      if has(s("synopsis-reviewers")){s("synopsis-reviewers")}
    }
  }
  if mode=="title"{title();identity(ack:true);declarations()}
  else if mode=="synopsis"{title();synopsis()}
  else if mode=="supplement"{title();block([Educational Technology Research and Development]);identity();supp();refs()}
  else{
    title()
    if named{identity()}
    abstract()
    let b=s("body")
    if has(b){
      let parts=b.at("children",default:(b,))
      let mi=parts.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[METHODS],[Method],[Materials and Methods]))
      let next=if mi==none{none}else{range(mi+1,parts.len()).find(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)}
      oni-run-in-headings({for (i,x) in parts.enumerate(){if next!=none and i==next{safe([AI use declaration],"ai-declaration",level:2)};x};if next==none{safe([AI use declaration],"ai-declaration",level:2)}},levels:(4,5))
    }else{safe([AI use declaration],"ai-declaration")}
    s("figures");s("tables");appendix();declarations()
    if named{field([Acknowledgments],"acknowledgements");field([Funding],"funding")}
    refs()
    field([Figure legends],"figure-legends")
    field([Table legends],"table-legends")
    if has(s("supplement")){if mode=="complete"{supp()}else{block([Supplementary information is supplied separately.])}}
    if mode=="complete" and ("synopsis-problem","synopsis-importance","synopsis-findings","synopsis-implications","synopsis-reviewers").any(k=>has(s(k))){pagebreak(weak:true);synopsis()}
  }
}
