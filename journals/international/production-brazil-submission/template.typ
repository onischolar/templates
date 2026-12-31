#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en)=if lang=="pt"{pt}else{en}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.at("title",default:""),author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(leading:lead,spacing:lead,first-line-indent:(amount:0pt,all:true),justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular")
  show quote.where(block:true):q=>block(width:100%,inset:(left:12.7mm),above:12pt,below:12pt,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set table(align:left+top,inset:(x:5pt,y:4pt),fill:(x,y)=>if y==0{rgb("#cccccc")}else{none})
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:7.25pt,spacing:7.25pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show:oni-figures.with(layout:p=>{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:false)
    let caption=(if p.number!=none{p.number}else{[]})+(if p.number!=none and p.title!=none{[. ]}else{[]})+(if p.title!=none{p.title}else{[]})
    let label()=if caption!=[]{block(width:100%,above:8pt,below:4pt,sticky:true,align(left,caption))}
    if p.above{label();p.body}else{p.body;label()}
    if p.translated!=none{block(width:100%,above:4pt,p.translated)}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  })
  set footnote.entry(separator:[])
  show footnote.entry:_=>[]
  show footnote:n=>[
    (#emph(tr([Nota de rodapé não admitida: incorpore este conteúdo ao texto ou à nota da tabela.],[Footnotes are not accepted: incorporate the following content into the text or a table note.])) #n.body)
  ]
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let title(t,translated:false)=if has(t){block(width:100%,above:8pt,below:10pt,sticky:true,align(center,text(size:18pt,style:if translated{"italic"}else{"normal"},weight:"regular",t)))}
  let combine(a,b)=if not has(a){b}else if not has(b)or a==b{a}else{a;parbreak();b}
  let people()=if named{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:3pt,justify:false)
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
    let list=authors.map(units).flatten().dedup()
    let ca=authors.find(a=>a.at("corresponding",default:false))
    let corr=if ca==none{""}else{ca.name}
    for a in authors{
      let ids=units(a).map(u=>str(list.position(x=>x==u)+1)).join(",")
      let star=(has(corr) and a.name==corr) or (authors.len()==1)
      block(width:100%,align(center,[#a.name#if has(ids){super(ids)}#if star{super("*")}#if has(a.at("orcid",default:"")){[ #a.orcid]}]))
    }
    for (idx,u) in list.enumerate(){block(width:100%)[#super(str(idx+1)) #u]}
    if has(s("correspondence")){section("correspondence",tr([Correspondência],[Correspondence]))}
    {
      let email=""
      if not has(email) and has(corr){
        let a=authors.find(a=>a.name==corr)
        if a!=none{email=a.at("email",default:"")}
      }
      if not has(email) and authors.len()==1{email=authors.first().at("email",default:"")}
      if has(email){block([#tr([Correspondência],[Correspondence]): #email])}
    }
  }
  let fronts()={
    title(meta.title)
    if named{people()}
    if has(s("abstract")) or ("aims","originality","method","findings","implications").any(k=>has(s("abstract-"+k))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract")}
      for (k,t) in (("aims",[Paper aims]),("originality",[Originality]),("method",[Research method]),("findings",[Main findings]),("implications",[Implications for theory and practice])){
        block(width:100%)[#strong(t): #if has(s("abstract-"+k)){s("abstract-"+k)}else{emph([Not supplied.])}]
      }
    }
    if meta.keywords_list.len()>0{block(width:100%,above:7pt)[#strong[Keywords:] #(meta.keywords_list.join(". ").trim(".")+".")]}
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([Referências],[References]))
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:12.7mm)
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
    let observed=query(<bh-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<bh-inline-art>])}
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
    let items=appendix-items(s("appendix")).map(x=>(..x,caption:tr([Apêndice],[Appendix])))+appendix-items(s("annexes")).map(x=>(..x,caption:tr([Anexo],[Annex])))
    for (i,p) in items.enumerate(){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        set text(size:10pt)
        set par(leading:7.25pt,spacing:7.25pt)
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:p.caption)
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#p.caption #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if p.add{heading(level:1)[#tr([Material adicional],[Additional material])]}
        p.content
      }
    }
  }
  let safe(k,t)=section(if named{k}else{"anonymous-"+k},t)
  let declaration(k,t,mandatory:false)={
    let a=if named{s(k)}else{s("anonymous-"+k)}
    if has(a){heading(numbering:none,t);a}
    else if mandatory{heading(numbering:none,t);emph(tr([Não informado.],[Not supplied.]))}
  }
  let funding()=if named{
    let v=g("funding_status",d:"unspecified")
    heading(numbering:none,tr([Financiamento],[Funding]))
    if has(s("funding")){s("funding")}
    else if v=="none"{tr([Este trabalho não contou com financiamento específico de instituições ou órgãos nos setores públicos, privados ou sem fins lucrativos.],[This research received no specific funding from public, commercial or not-for-profit agencies.])}
    else {emph(tr([Não informado.],[Not supplied.]))}
  }
  let conflicts()={
    let a=if named{s("conflicts")}else{s("anonymous-conflicts")}
    let v=g("conflict_status",d:"unspecified")
    heading(numbering:none,tr([Conflitos de interesse],[Conflict of interest]))
    if has(a){a}
    else if v=="none"{tr([Os autores declaram não haver conflitos de interesse pertinentes.],[The authors declare no relevant conflicts of interest.])}
    else{emph(tr([Não informado.],[Not supplied.]))}
  }
  let authorship()={
    heading(numbering:none,tr([Identificação dos autores],[Authorship information]))
    title(meta.title)
    if named{
      people()
      section("acknowledgements",tr([Agradecimentos],[Acknowledgments]))
      funding()
      section("author-contributions",tr([Contribuições dos autores],[Author contributions]))
      section("author-responsibility",tr([Responsabilidade dos autores],[Author responsibility]))
      if has(s("originality-declaration")){section("originality-declaration",tr([Declaração de originalidade],[Originality statement]))}
      else{heading(numbering:none,tr([Declaração de originalidade],[Originality statement]));emph(tr([Não informado.],[Not supplied.]))}
    }
    conflicts()
    declaration("data-availability",tr([Disponibilidade de dados],[Data availability]),mandatory:true)
    safe("ethics",tr([Ética],[Ethics]))
    section("open-science",tr([Ciência aberta],[Open science]))
    
  }
  let cover()={
    heading(numbering:none)[Cover letter]
    title(meta.title)
    if named{
      people()
      section("cover-letter",[Letter])
      section("cover-scope",[Fit to editorial scope])
      section("cover-aims",[Aims])
      section("cover-method",[Research method])
      section("cover-findings",[Main results])
      section("cover-contribution",[Theoretical and practical contribution])
      section("prior-publication",[Previous conference or preprint version])
    }
  }
  if mode=="cover"{cover();return}
  if mode=="authorship"{authorship();return}
  fronts()
  inline-artwork(s("body"))
  section("ai-use",[Artificial Intelligence Use Statement])
  if mode=="main"{
    if named and ("acknowledgements","author-contributions","funding","author-responsibility","correspondence","originality-declaration","conflicts","data-availability","ethics").any(k=>has(s(k))){
      block(emph(tr([As declarações e informações de autoria estão na exportação Identificação dos autores.],[The declarations and author information are in the Authorship export.])))
    }
    if ("anonymous-conflicts","anonymous-data-availability","anonymous-ethics","open-science").any(k=>has(s(k))){
      block(emph(tr([As declarações anônimas estão na exportação Identificação dos autores.],[The review-safe declarations are in the Authorship export.])))
    }
    if named and ("cover-letter","cover-scope","cover-aims","cover-method","cover-findings","cover-contribution","prior-publication").any(k=>has(s(k))){block(emph([The cover letter is in the Cover letter export.]))}
  }
  refs()
  appendix()
  if mode=="complete"{
    pagebreak(weak:true)
    authorship()
    pagebreak(weak:true);cover()
  }
}
