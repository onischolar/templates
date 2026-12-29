#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="en"{en}else if lang=="es"{es}else{pt}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:30mm),header:context{
    if counter(page).get().first()>1{
      move(dx:-22mm,grid(columns:(5mm,1fr),column-gutter:3mm,align:(left+horizon,left+horizon),image("journal-logo.png",width:5mm,alt:"Perspectivas em Ciência da Informação"),if named{text(size:8pt,authors.map(a=>a.name).join("; "))}else{[]}))

    }
  },footer:context{
    align(if calc.rem(counter(page).get().first(),2)==0{left}else{right},text(size:7pt,[#counter(page).get().first() de #counter(page).final().first()]))
  })
  set text(font:("Century Gothic",)+latin-sans,size:11pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:11.5pt,spacing:11.5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:22.5pt,below:11.5pt,sticky:true)
  show heading.where(level:1):h=>context{
    block(width:100%,above:22.5pt,below:11.5pt,sticky:true,[#if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}#upper(h.body)])
  }
  show quote.where(block:true):q=>block(width:100%,inset:(left:40mm),above:12pt,below:12pt,{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure.caption(position:top,separator:[ – ])
  show:oni-figures.with(layout:p=>{
    set text(size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    let cap=(if p.number!=none{strong(p.number)}else{[]})+(if p.number!=none and p.title!=none{[ – ]}else{[]})+if p.title!=none{p.title}else{[]}
    if has(cap){block(width:100%,above:6pt,below:4pt,sticky:true,align(center,cap))}
    p.body
    if p.translated!=none{block(width:100%,above:4pt,align(center,p.translated))}
    if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
    p.footnotes
  })
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let section(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let field(t,v)=if has(v){block(width:100%)[#strong(t) #v]}
  let people()=if named{
    for a in authors{
      block(width:100%)[#strong(a.name)]
      for u in a.affiliation_list{if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    field(tr([Correspondência:],[Correspondence:],[Correspondencia:]),s("correspondence"))
  }
  let title(code)={
    let t=if lang==code{meta.title}else{g("title_"+code)}
    let sub=if lang==code{combine(g("subtitle"),g("subtitle_"+code))}else{g("subtitle_"+code)}
    if has(t){block(width:100%,above:0pt,below:3pt,sticky:true,align(right,strong(upper(t))))}
    if has(sub){block(width:100%,above:0pt,below:3pt,sticky:true,align(right,sub))}
  }
  let abstract(code)={
    let a=if lang==code{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
    let k=if lang==code{meta.keywords_list.join(". ")}else if code=="en"{meta.keywords_en_list.join(". ")}else{g("keywords_"+code)}
    set text(lang:code,size:8pt)
    set par(first-line-indent:0pt,leading:2.9pt,spacing:2.9pt)
    if has(a){block(width:100%,below:3pt,sticky:true,strong(if code=="pt"{[RESUMO]}else if code=="es"{[RESUMEN]}else{[ABSTRACT]}));a;parbreak()}
    if has(k){block(width:100%,above:3pt)[#strong(if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras clave:]}else{[Keywords:]}) #k.]}
  }
  let declarations()={
    if named{
      section("author-contributions",[Contribuições das autorias])
      section("acknowledgements",[Agradecimentos])
      section("funding",[Financiamento])
      section("open-science",[Conformidade com a Ciência Aberta])
    }
    section(if named{"conflicts"}else{"anonymous-conflicts"},[Conflitos de interesse])
    section(if named{"ethics"}else{"anonymous-ethics"},[Ética])
  }
  let front(flexible:true)={
    title("pt")
    if has(s("abstract")) or has(s("abstract-pt")) or has(s("abstract-en")){v(44mm)}
    abstract("pt")
    if has(s("abstract-en")) or lang=="en" or has(g("title_en")){v(10mm)}
    title("en")
    abstract("en")
    if lang not in ("pt","en"){title(lang);abstract(lang)}
    else if has(s("abstract-es")) or has(g("title_es")){v(10mm);title("es");abstract("es")}
    let d=s(if named{"data-availability"}else{"anonymous-data-availability"})
    if has(d){
      if flexible{v(1fr)}
      block(width:100%,inset:(left:5mm),above:12pt,sticky:true,text(size:8pt)[#strong[DECLARAÇÃO DE DISPONIBILIDADE DE DADOS] #linebreak() #d])
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    align(left,render-bib(s("bibliography"),size:11pt,leading:3.8pt,entry-spacing:14.8pt,hanging-indent:0pt))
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
    let observed=query(<pci-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<pci-inline-art>])}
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
    let items=appendix-items(s("appendix")).map(x=>(..x,caption:tr([Apêndice],[Appendix],[Apéndice])))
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
        if p.add{heading(level:1)[#tr([Material adicional],[Additional material],[Material adicional])]}
        p.content
      }
    }
  }
  let supplement(with-refs:true)={
    section("supplementary-material",tr([Material suplementar],[Supplementary material],[Material complementario]))
    appendix()
    if with-refs{refs()}
  }
  if mode=="authorship"{title(lang);people();declarations();section(if named{"data-availability"}else{"anonymous-data-availability"},[Declaração de disponibilidade de dados]);return}
  if mode=="supplement"{supplement();return}
  context{
    let fits=measure(block(width:150mm,front(flexible:false))).height<=247mm
    front(flexible:fits)
    if fits and has(s("body")){pagebreak(weak:true)}
  }
  if named{people()}
  inline-artwork(s("body"))
  section("conclusions",tr([Considerações finais],[Final considerations],[Consideraciones finales]))
  refs()
  section("glossary",tr([Glossário],[Glossary],[Glosario]))
  declarations()
  supplement(with-refs:false)
}
