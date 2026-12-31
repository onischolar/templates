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
  set text(font:("Times New Roman",)+latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em,lang:"en")
  set par(leading:5pt,spacing:6pt,first-line-indent:.35in,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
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
  show footnote.entry:e=>context{if not query(<ahse-table-note>).any(q=>q.value.loc==e.note.location()){e}}
  let table-body(body,after:none)=context{
    let start=here()
    counter("ahse-table-note").update(0)
    {
      show footnote:f=>{
        counter("ahse-table-note").step()
        context{
          let mark=numbering("a",counter("ahse-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ahse-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context for q in query(selector(<ahse-table-note>).after(start).before(here())){block(width:100%,above:3pt,[#super(q.value.mark) #q.value.body])}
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
  let identity()=if named{
    align(left,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if has(a.at("orcid",default:"")){[ (ORCID #a.orcid)]}]).join([, ]))
    for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
    for a in corr{block([*Corresponding author:* #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
    field([Author note],"author-note")
    if has(s("title-note")){s("title-note")}
    field([Acknowledgments],"acknowledgements")
    field([Funding],"funding")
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
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:.35in,leading:5pt,entry-spacing:6pt)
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
  let body()={
    let b=s("body")
    if has(b){
      let parts=b.at("children",default:(b,))
      let mi=parts.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[METHODS],[Method],[Materials and Methods]))
      let next=if mi==none{none}else{range(mi+1,parts.len()).find(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)}
      oni-run-in-headings({for (i,x) in parts.enumerate(){if next!=none and i==next{safe([AI use declaration],"ai-declaration",level:2)};x};if next==none{safe([AI use declaration],"ai-declaration",level:2)}},levels:(4,5))
    }else{safe([AI use declaration],"ai-declaration")}
    s("figures");s("tables");appendix()
  }
  let capture(content)={
    show figure.where(kind:image):f=>context{
      let q=oni-parts(f)
      let n=numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))
      pdf.artifact([#metadata((n:n,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},alt:f.at("alt",default:none)))<ahse-img>])
      block(width:100%,above:4pt,below:4pt,align(left,move(dx:-.75in,box(width:.7in,text(size:8pt)[Fig. #n here]))))
    }
    content
  }
  let deferred(captions:false)=context{
    for r in query(<ahse-img>).map(q=>q.value){
      if captions{block(width:100%,sticky:true,[#strong[Fig. #r.n] #r.title])}
      else{
        set figure(supplement:[Fig.],numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure "+str(r.n)})
        oni-figure(r.body,caption:none)
        v(8pt,weak:true)
      }
    }
  }
  if mode=="title"{title();identity();declarations()}
  else if mode=="supplement"{title();block([Advances in Health Sciences Education]);identity();supp();refs()}
  else{
    title();identity();abstract();capture(body());declarations();refs()
    context if query(<ahse-img>).len()>0 or has(s("figure-legends")){
      heading[Figure Legends]
      deferred(captions:true)
      if has(s("figure-legends")){s("figure-legends")}
    }
    field([Table legends],"table-legends")
    if mode=="complete"{deferred()}
    if has(s("supplement")){if mode=="complete"{supp()}else{block([Supplementary information is supplied separately.])}}
  }
}
