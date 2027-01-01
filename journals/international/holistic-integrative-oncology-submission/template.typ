#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let part=g("document_part",d:"main")
  let article=g("article_type",d:"research")
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().dedup(key:u=>u.name)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:5pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show footnote.entry:f=>context{if not query(<hio-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-notes(p)=context{
    let start=here()
    counter("hio-table-note").update(0)
    {
      show footnote:f=>{
        counter("hio-table-note").step()
        context{
          let mark=numbering("a",counter("hio-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<hio-table-note>]
        }
      }
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      p.body
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:3pt,p.note)}
    }
    context{
      let notes=query(selector(<hio-table-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}
      if notes.len()>0{counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{table-notes(p)}else{oni-figure-layout(p)})
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption.where(position:bottom): c=>context{[#if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering)])}#h(.3em)#c.body]}
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:4pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  let sec(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let title-line()=block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))
  let front()={
    title-line()
    if authors.len()>0{
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let c=authors.find(a=>has(a.at("email",default:"")));if c!=none{corr=(c,)}}
      block(above:4pt,below:6pt,authors.map(a=>{
        let ix=a.affiliation_list.map(u=>units.position(x=>x.name==u.name)+1).dedup()
        [#a.name#if ix.len()>0{super(ix.map(str).join(","))}#if a in corr{super(sym.ast)}#if has(a.at("note",default:"")){footnote(numbering:_=>[],a.note)}]
      }).join(", "))
      for (i,u) in units.enumerate(){block([#super(str(i+1)) #u.name])}
      for a in authors{if has(a.at("email",default:"")){block([#if a in corr{[Correspondence: ]}#a.name, #a.email])};if has(a.at("orcid",default:"")){block([#a.name: #a.orcid])}}
      if has(g("correspondence_address")){block(g("correspondence_address"))}
    }
    if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
    if has(safe("funding")){heading(numbering:none)[Funding];safe("funding")}
  }
  let abstract()={
    let ks=(("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]))
    if has(s("abstract")) or ks.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      s("abstract")
      for (k,l) in ks{if has(s(k)){if article=="research" or article=="brief"{block([#strong(l): #s(k)])}else{block(s(k))}}}
    }
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let ai(level:2)=if has(safe("ai-methods")){heading(numbering:none,level:level)[Use of artificial intelligence];safe("ai-methods")}
  let body()={
    sec("introduction",[Introduction])
    let method-slot=has(s("methods"))
    if method-slot{sec("methods",[Methods]);ai()}
    let b=s("body")
    let nodes=if has(b){b.fields().at("children",default:(b,))}else{()}
    let inside=false
    let done=method-slot
    for e in nodes{
      if e.func()==heading and e.fields().at("depth",default:0)==1{
        if inside and not done{ai();done=true}
        inside=e.body in ([Methods],[Materials and methods],[Materials and Methods],[Methodology])
      }
      e
    }
    if not done{ai(level:if inside{2}else{1})}
  }
  let declarations()={
    let ks=(("author-contributions",[Author contributions]),("competing-interests",[Competing interests]),("ethics-statement",[Ethics approval]),("consent-participate",[Consent to participate]),("consent-publication",[Consent for publication]),("data-availability",[Data availability]))
    if has(s("body")) or ks.any(x=>has(safe(x.first()))){
      heading(numbering:none)[Statements and Declarations]
      for (k,l) in ks{if has(safe(k)) or (k=="competing-interests" and has(s("body"))){heading(numbering:none,level:2,l);safe(k)}}
    }
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:5pt,hanging-indent:1.5em)}else{s("bib_manual")}
  }
  let supp()=if has(s("supplement")){
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:n=>"S"+str(n));set math.equation(numbering:n=>"(S"+str(n)+")")
    sec("supplement",[Supplementary information])
  }
  if part=="title-page"{front();return}
  if part=="supplement"{front();supp();return}
  front()
  if has(s("body")) or has(s("abstract")){pagebreak(weak:true)}
  counter(footnote).update(0)
  abstract();body();s("figures");s("tables")
  if has(s("appendix")){
    let d=s("appendix")
    let ns=d.fields().at("children",default:(d,))
    let starts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).fields().at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    if starts.len()==0{heading[Appendix];d}else{for (i,st) in starts.enumerate(){ns.at(st);let stop=starts.at(i+1,default:ns.len());((if i==0{ns.slice(0,st)}else{()})+ns.slice(st+1,stop)).join()}}
  }
  declarations();bib()
  if part=="complete"{supp()}
}
