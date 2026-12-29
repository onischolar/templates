#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let pt=meta.lang_code.starts-with("pt")
  let L(en,br)=if pt{br}else{en}
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let lead=15.6pt
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let safe(k)=if named{combine(s(k),s(k+"-blind"))}else{s(k+"-blind")}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let statement(k,t)=if has(safe(k)){heading(numbering:none,t);safe(k)}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code.split("-").first(),top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:"yes")=="yes" and mode in ("main","complete")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",size:12pt)
  show heading.where(level:5):set text(style:"italic",size:12pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:L([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:L([Table],[Tabela]),numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title-sheet(abstract:true)={
    block(width:100%,above:0pt,below:15pt,sticky:true,strong(meta.title))
    if named{
      let units(a)=a.affiliation_list.map(x=>x.name).filter(has).dedup()
      let all-units=authors.map(units).flatten().dedup()
      let mark(i)=numbering("a",i+1)
      for a in authors{
        let marks=units(a).map(u=>mark(all-units.position(x=>x==u)))
        block(width:100%)[#strong(a.name)#if marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false){super("*")}]
        if has(a.at("email",default:"")){block(width:100%,a.email)}
        if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #link("https://orcid.org/"+a.orcid,a.orcid)]}
      }
      for (i,u) in all-units.enumerate(){block(width:100%)[#super(mark(i)) #u]}
      if has(g("correspondence_address")){block(width:100%)[#strong(L([Correspondence address:],[Endereço para correspondência:])) #g("correspondence_address")]}
      if has(g("trial_registration")){block(width:100%)[#strong(L([Trial registration:],[Registro do ensaio clínico:])) #g("trial_registration")]}
    }
    if abstract{
      let labels=(("background",L([Background],[Contexto])),("objectives",L([Objectives],[Objetivos])),("methods",L([Methods],[Métodos])),("results",L([Results],[Resultados])),("conclusion",L([Conclusion],[Conclusão])))
      if has(s("abstract")) or labels.any(x=>has(s("abstract-"+x.first()))){
        heading(numbering:none,L([Abstract],[Resumo]))
        if has(s("abstract")){s("abstract")}
        for (key,label) in labels{
          if has(s("abstract-"+key)){block(width:100%)[#strong[#label:] #s("abstract-"+key)]}
        }
      }
      if meta.keywords_list.len()>0{block(width:100%,above:lead)[#strong(L([Keywords:],[Palavras-chave:])) #meta.keywords_list.sorted(key:lower).join("; ")]}
    }
  }
  let body-with-ethics()={
    let c=s("body")
    let nodes=if has(c){c.at("children",default:(c,))}else{()}
    let mid=nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in ([Methods],[Materials and methods],[Materials and Methods],[Method],[Métodos],[Material e métodos],[Materiais e Métodos]))
    let stop=if mid!=none{range(mid+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:nodes.at(i).at("level",default:1))==1)}else{none}
    let ethics()=if has(safe("ethics")){parbreak();block(width:100%)[#strong(L([Ethical approval:],[Aprovação ética:])) #safe("ethics")];parbreak()}
    for (i,node) in nodes.enumerate(){if i==stop{ethics()};node}
    if stop==none{ethics()}
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,L([References],[Referências]))
    render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }
    let artwork-node(el)=el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())
  let chunks(c)=if not has(c){()}else{
    let out=()
    let run=[]
    for el in c.at("children",default:(c,)){
      if el.func()==parbreak or artwork-node(el){
        if has(run){out+=((body:run,art:false),);run=[]}
        if artwork-node(el){out+=((body:el,art:true),)}
      }else{run+=el}
    }
    if has(run){out+=((body:run,art:false),)}
    out
  }
  let references(c)={
    if c.func()==ref{return(c.target,)}
    if c.has("children"){return c.children.map(references).flatten()}
    if c.has("body"){return references(c.body)}
    if c.has("child"){return references(c.child)}
    ()
  }
  let inline-artwork(c)=context{
    let primary=chunks(c)
    let external=("tables","figures").map(k=>chunks(s(k))).flatten()
    if external.len()==0 and not primary.any(x=>x.art){c;return}
    let records=primary+external
    let observed=query(<bjpt-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bjpt-art>])}
        f
      }
      records.at(i).body
      parbreak()
    }
    for i in range(primary.len()){
      if destinations.at(i)==none{emit(i)}
      for k in range(records.len()).filter(k=>destinations.at(k)==i){emit(k)}
    }
    for i in range(primary.len(),records.len()).filter(i=>destinations.at(i)==none){emit(i)}
  }


    let appendix-items(c)=if not has(c){()}else{
    let pieces=c.at("children",default:(c,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    range(calc.max(cuts.len(),1)).map(i=>{
      let begin=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      (content:pieces.slice(begin,end).join(),add:cuts.len()==0)
    })
  }
  let appendix()={
    let items=appendix-items(s("appendix")).map(x=>(..x,caption:[Appendix]))
    for (i,p) in items.enumerate(){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:p.caption)
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#p.caption #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if p.add{heading(level:1)[#[Appendix]]}
        p.content
      }
    }
  }


  let disclosures()={
    if named{section("author-contributions",L([Author contributions],[Contribuições dos autores]));section("author-information",L([Author information],[Informações dos autores]));section("funding",L([Funding],[Financiamento]))}
    statement("competing-interests",L([Declaration of interest],[Conflito de interesses]))
    if mode=="title-page" and named{section("acknowledgements",L([Acknowledgements],[Agradecimentos]))}
  }
  let supplement()=if has(s("supplementary")){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    counter(math.equation).update(0)
    set math.equation(numbering:"(S1)")
    section("supplementary",L([Supplementary material],[Material suplementar]))
  }
  let supplement-index()=if has(s("supplementary")){block(width:100%,above:lead)[Your supplementary material is in the Supplementary material export.]}
  if mode=="title-page"{title-sheet(abstract:false);disclosures()}
  else if mode=="supplement"{supplement()}
  else if mode=="highlights"{section("highlights",[Highlights])}
  else{
    title-sheet()
    inline-artwork(body-with-ethics())
    section("conclusions",L([Conclusions],[Conclusão]))
    statement("acknowledgements",L([Acknowledgements],[Agradecimentos]))
    statement("data-availability",L([Data availability],[Disponibilidade de dados]))
    statement("ai-declaration",L([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],[Declaração sobre inteligência artificial]))
    disclosures()
    refs()
    appendix()
    if mode=="complete"{section("highlights",[Highlights]);supplement()}
    else{if has(s("highlights")){block(width:100%,above:lead)[Your highlights are available in the Highlights export.]};supplement-index()}
  }
}
