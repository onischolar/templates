#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:4cm),table-align:left)
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let words(k)={
    let labels=(
      "table":(pt:"Tabela",en:"Table",es:"Tabla"),
      "figure":(pt:"Figura",en:"Figure",es:"Figura"),
      "appendix":(pt:"Apêndice",en:"Appendix",es:"Apéndice"),
      "refs":(pt:"Referências",en:"References",es:"Referencias"),
      "conclusions":(pt:"Conclusões",en:"Conclusions",es:"Conclusiones"),
      "thanks":(pt:"Agradecimentos",en:"Acknowledgments",es:"Agradecimientos"),
      "funding":(pt:"Financiamento",en:"Funding",es:"Financiación"),
      "data":(pt:"Disponibilidade de dados",en:"Data availability",es:"Disponibilidad de datos"),
      "conflict":(pt:"Conflitos de interesse",en:"Conflicts of interest",es:"Conflictos de intereses"),
      "contribution":(pt:"Contribuição de autoria",en:"Author contributions",es:"Contribuciones de autoría"),
      "ethics":(pt:"Ética em pesquisa",en:"Research ethics",es:"Ética de investigación"),
      "ai":(pt:"Uso de inteligência artificial",en:"Use of artificial intelligence",es:"Uso de inteligencia artificial"),
      "author-info":(pt:"Informações dos autores",en:"Author information",es:"Información de autores"),
      "titlepage":(pt:"Folha de rosto",en:"Title page",es:"Portada"),
      "open-science":(pt:"Conformidade com a Ciência Aberta",en:"Open Science conformity",es:"Conformidad con la Ciencia Abierta"),
      "translation":(pt:"Declaração de tradução",en:"Translation declaration",es:"Declaración de traducción"),
      "agreement":(pt:"Concordância de autoria",en:"Authorship agreement",es:"Conformidad de autoría"),
      "supplement":(pt:"Material suplementar",en:"Supplementary material",es:"Material suplementario"),
      "notice":(pt:"As informações complementares estão na exportação de declarações e materiais suplementares.",en:"Your supporting information is in the Supporting declarations export.",es:"La información complementaria está en la exportación de declaraciones y materiales suplementarios."),
      "title-notice":(pt:"Os dados completos dos autores estão na exportação Folha de rosto.",en:"Full author details are in the Title page export.",es:"Los datos completos de los autores están en la exportación Portada."),
      "address":(pt:"Endereço para correspondência",en:"Correspondence address",es:"Dirección de correspondencia"),
    )
    let v=labels.at(k)
    v.at(lang,default:v.pt)
  }
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let safe(k)=if named{combine(s(k),s(k+"-blind"))}else{s(k+"-blind")}
  let section(t,c)=if has(c){heading(numbering:none,t);c}
  let aside(k,t)=section(t,s(k))
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  let face=latin-serif
  set text(font:face,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:10pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,style:"italic")
  show heading.where(level:5):set text(size:11pt)
  show quote.where(block:true):set text(size:11pt,style:"normal")
  show quote.where(block:true):set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  show figure.where(kind:table):set figure(supplement:words("table"))
  show figure.where(kind:image):set figure(supplement:words("figure"))
  set figure.caption(position:top,separator:[ – ])
  set figure(gap:5pt)
  show:oni-figures.with(layout:p=>{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
    p.words
    if has(p.captions){block(width:100%,above:8pt,below:5pt,sticky:true,align(left,p.captions))}
    p.body
    if p.note!=none{block(width:100%,above:5pt,align(left,p.note))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:right)
  let labels=(pt:[Resumo:],en:[Abstract:],es:[Resumen:])
  let keys=(pt:[Palavras-chave:],en:[Keywords:],es:[Palabras clave:])
  let title(code)=if code==lang{meta.title}else{g("title_"+code)}
  let abs(code)=if code==lang{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
  let keywords(code)={
    let translated=if code=="en"{meta.keywords_en_list}else{g("keywords_"+code).split(regex(";\\s*"))}
    (if code==lang{meta.keywords_list+translated}else{translated}).filter(x=>x!="").dedup().join("; ")
  }
  let languages=("pt","en","es")
  let heading-title(code,primary:false)=if has(title(code)){
    block(width:100%,above:6pt,below:8pt,sticky:true,align(center,text(size:if primary{16pt}else{12pt},weight:if primary{"bold"}else{"regular"},title(code))))
  }
  let abstract(code)={
    let v=abs(code)
    let k=keywords(code)
    if has(v) or has(k){
      set text(lang:code,size:12pt)
      set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
      if has(v){block(width:100%,below:4pt)[#strong(labels.at(code)) #v]}
      if has(k){block(width:100%,above:6pt,below:6pt)[#strong(keys.at(code)) #k]}
    }
  }
  let people(full:false)=if named{
    for x in a{
      set text(size:11pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      align(center,strong(x.name))
      let units=x.affiliation_list.map(u=>u.name).filter(has)
      if units.len()>0{align(center,units.join("; "))}
      if has(x.at("orcid",default:"")){align(center,[ORCID: #link("https://orcid.org/"+x.orcid,x.orcid)])}
      if has(x.at("email",default:"")){align(center,x.email)}
      parbreak()
    }
    if full{aside("author-information",words("author-info"))}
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
    let observed=query(<rbhe-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<rbhe-art>])}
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
    let items=appendix-items(s("appendix")).map(x=>(..x,caption:words("appendix")))
    for (i,p) in items.enumerate(){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:p.caption)
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong[#p.caption #letter. #h.body])
        show figure:set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        if p.add{heading(level:1)[#words("appendix")]}
        p.content
      }
    }
  }

  let cover()={
    heading(numbering:none,words("titlepage"))
    heading-title(lang,primary:true)
    for code in languages.filter(x=>x!=lang){heading-title(code)}
    people(full:true)
    if named and has(g("correspondence_address")){section(words("address"),g("correspondence_address"))}
  }
  let supporting()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if named{
      aside("funding",words("funding"))
      aside("author-contributions",words("contribution"))
      aside("authorship-agreement",words("agreement"))
      aside("open-science",words("open-science"))
      aside("translation-declaration",words("translation"))
    }
    section(words("ethics"),safe("ethics"))
    section(words("data"),safe("data-availability"))
    section(words("conflict"),safe("competing-interests"))
    aside("supplementary",words("supplement"))
  }
  let supplementary-content=has(s("supplementary")) or (named and ("funding","author-contributions","authorship-agreement","open-science","translation-declaration").any(k=>has(s(k)))) or ("data-availability","competing-interests","ethics").any(k=>has(safe(k)))
  if mode=="title-page"{cover()}
  else if mode=="support"{heading-title(lang,primary:true);supporting()}
  else{
    let types=(article:(pt:"Artigo original",en:"Research article",es:"Artículo original"),translation:(pt:"Tradução",en:"Translation",es:"Traducción"),interview:(pt:"Entrevista",en:"Interview",es:"Entrevista"),review:(pt:"Resenha",en:"Review",es:"Reseña"))
    let kind=types.at(g("article_type",d:"article"),default:types.article)
    align(center,text(size:11pt,weight:"bold",kind.at(lang,default:kind.pt)))
    heading-title(lang,primary:true)
    for code in languages.filter(x=>x!=lang){heading-title(code)}
    people()
    for code in (lang,)+languages.filter(x=>x!=lang){abstract(code)}
    if has(s("body")){pagebreak(weak:true);inline-artwork(s("body"))}
    else{inline-artwork(none)}
    aside("conclusions",words("conclusions"))
    if (named and has(s("acknowledgements"))) or has(safe("ai-declaration")){
      heading(numbering:none,words("thanks"))
      if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
      if has(safe("ai-declaration")){strong(words("ai")+": ");safe("ai-declaration")}
    }
    if has(slots.bibliography){heading(numbering:none,words("refs"));align(left,render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:12.7mm))}
    appendix()
    if mode=="complete"{pagebreak(weak:true);cover();supporting()}
    else{
      if named and (has(s("author-information")) or has(g("correspondence_address"))){block(width:100%,above:12pt,text(size:10pt,style:"italic",words("title-notice")))}
      if supplementary-content{block(width:100%,above:8pt,text(size:10pt,style:"italic",words("notice")))}
    }
  }
}
