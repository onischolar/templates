#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:4cm))
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let words(k)={
    let texts=("table":(pt:"Tabela",en:"Table",es:"Tabla",fr:"Tableau",de:"Tabelle",it:"Tabella"),"figure":(pt:"Figura",en:"Figure",es:"Figura",fr:"Figure",de:"Abbildung",it:"Figura"),"appendix":(pt:"Apêndice",en:"Appendix",es:"Apéndice",fr:"Annexe",de:"Anhang",it:"Appendice"),"refs":(pt:"Referências",en:"References",es:"Referencias",fr:"Références",de:"Literatur",it:"Riferimenti"),"conclusions":(pt:"Considerações finais",en:"Conclusions",es:"Conclusiones",fr:"Conclusion",de:"Schlussfolgerungen",it:"Conclusioni"),"thanks":(pt:"Agradecimentos",en:"Acknowledgements",es:"Agradecimientos",fr:"Remerciements",de:"Danksagung",it:"Ringraziamenti"),"data":(pt:"Declaração sobre disponibilidade de dados",en:"Data availability statement",es:"Declaración de disponibilidad de datos",fr:"Déclaration de disponibilité des données",de:"Erklärung zur Datenverfügbarkeit",it:"Dichiarazione di disponibilità dei dati"),"contribution":(pt:"Declaração de autoria",en:"Author contributions",es:"Contribución de autores",fr:"Contributions des auteurs",de:"Autorenbeiträge",it:"Contributi degli autori"),"conflict":(pt:"Declaração de conflito de interesse",en:"Conflict of interest statement",es:"Declaración de conflictos de interés",fr:"Conflits d’intérêts",de:"Interessenkonflikte",it:"Conflitti di interesse"),"ethics":(pt:"Ética na pesquisa",en:"Research ethics",es:"Ética de investigación",fr:"Éthique de la recherche",de:"Forschungsethik",it:"Etica della ricerca"),"ai":(pt:"Uso de inteligência artificial",en:"Use of artificial intelligence",es:"Uso de inteligencia artificial",fr:"Utilisation de l’intelligence artificielle",de:"Einsatz künstlicher Intelligenz",it:"Uso dell’intelligenza artificiale"),"support":(pt:"Material suplementar",en:"Supplementary material",es:"Material suplementario",fr:"Matériel supplémentaire",de:"Ergänzungsmaterial",it:"Materiale supplementare"),"author-info":(pt:"Informações dos autores",en:"Author information",es:"Información de autores",fr:"Informations sur les auteurs",de:"Autoreninformationen",it:"Informazioni sugli autori"),"notice":(pt:"As informações complementares fornecidas estão na exportação Declarações complementares.",en:"Your supporting information is in the Supporting declarations export.",es:"La información complementaria está en la exportación Declaraciones complementarias.",fr:"Vos informations complémentaires sont dans l’export Déclarations complémentaires.",de:"Ihre ergänzenden Angaben stehen im Export Ergänzende Erklärungen.",it:"Le informazioni integrative sono nell’esportazione Dichiarazioni integrative."),"funding":(pt:"Financiamento",en:"Funding",es:"Financiación",fr:"Financement",de:"Finanzierung",it:"Finanziamento"))
    let v=texts.at(k)
    v.at(lang,default:v.pt)
  }
  let combine(a,b)=if not has(a){b}else if not has(b) or a==b{a}else{a;parbreak();b}
  let safe(k)=if named{if has(s(k)){s(k)}else{s(k+"-blind")}}else{s(k+"-blind")}
  let section(t,c)=if has(c){heading(numbering:none,t);c}
  let field(t,c)=if has(c){block(width:100%)[#strong(t) #c]}
  let aside(k,t)=if has(s(k)){section(t,s(k))}
  set document(title:meta.title,author:a.map(x=>x.name))
  let face=("Garamond",)+latin-serif
  let titleface=("Calibri",)+latin-sans
  set page(paper:"a4",margin:20mm,numbering:none,header:context align(right,text(font:face,size:10pt,counter(page).display("1"))))
  set text(font:face,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:20mm,all:true),leading:1.8pt,spacing:1.8pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",fill:black)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:13.8pt,below:13.8pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,text(weight:"bold",upper(h.body)))
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  show figure.where(kind:table):set figure(supplement:words("table"))
  show figure.where(kind:image):set figure(supplement:words("figure"))
  set figure.caption(position:top,separator:[ : ])
  set figure(gap:4pt)
  show:oni-figures.with(layout:p=>{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
    let cap=(if p.number!=none{strong(p.number)}else{[]})+(if p.number!=none and p.title!=none{[: ]}else{[]})+if p.title!=none{p.title}else{[]}
    if has(cap){block(width:100%,above:8pt,below:5pt,sticky:true,align(center,cap))}
    p.body
    if p.translated!=none{block(width:100%,above:4pt,align(center,p.translated))}
    if p.note!=none{block(width:100%,above:5pt,align(center,p.note))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:right)
  let labels=(pt:[RESUMO],en:[ABSTRACT],es:[RESUMEN],fr:[RÉSUMÉ],de:[ZUSAMMENFASSUNG],it:[RIASSUNTO])
  let keys=(pt:[Palavras-chave:],en:[Keywords:],es:[Palabras clave:],fr:[Mots-clés:],de:[Schlüsselwörter:],it:[Parole chiave:])
  let title(code)=if code==lang{meta.title}else{g("title_"+code)}
  let abs(code)=if code==lang{combine(s("abstract"),s("abstract-"+code))}else{s("abstract-"+code)}
  let keywords(code)={
    let translated=if code=="en"{meta.keywords_en_list}else{g("keywords_"+code).split(regex(";\\s*"))}
    (if code==lang{meta.keywords_list+translated}else{translated}).filter(x=>x!="").dedup().map(lower).join(", ")
  }
  let languages=("pt","en","es")
  let heading-title(code,primary:false)=if has(title(code)){
    block(width:100%,above:6pt,below:10pt,sticky:true,align(center,text(font:titleface,size:if primary{14pt}else{12pt},weight:"bold",style:"normal",fill:black,upper(title(code)))))
  }
  let abstract(code)={
    let v=abs(code);let k=keywords(code)
    if has(v) or has(k){
      set text(lang:code,size:12pt)
      set par(first-line-indent:0pt,leading:1.8pt,spacing:4pt,justify:true)
      if has(v){block(width:100%,below:4pt)[#strong(labels.at(code)+[:]) #v]}
      if has(k){block(width:100%,above:6pt,below:6pt)[#strong(keys.at(code)) #k]}
    }
  }
  let people()=if named{
    for (i,x) in a.enumerate(){
      set text(font:titleface,size:11pt)
      set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
      align(right,[#strong(upper(x.name))#if x.affiliation_list.len()>0{super(str(i+1))}])
      if has(x.at("orcid",default:"")){align(right,[ORCID: #link("https://orcid.org/"+x.orcid,x.orcid)])}
      if has(x.at("email",default:"")){align(right,x.email)}
    }
    v(10pt)
    for (i,x) in a.enumerate(){
      if x.affiliation_list.len()>0{block(width:100%,text(font:titleface,size:11pt)[#(i+1) #x.affiliation_list.map(u=>u.name).join("; ")])}
    }
  }
  let declarations()={
    if named{section(words("contribution"),s("author-contributions"))}
    section(words("data"),safe("data-availability"))
    section(words("conflict"),safe("competing-interests"))
  }
  let supporting()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if named{aside("author-information",words("author-info"))}
    section(words("ethics"),safe("ethics"))
    section(words("ai"),safe("ai-declaration"))
    aside("supplementary",words("support"))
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
    let observed=query(<education-inline-art>).map(x=>x.value)
    let targets=records.enumerate().map(((i,x))=>{
      let seen=observed.filter(y=>y.index==i and y.target!=none)
      if seen.len()==1 and (x.art or i>=primary.len()) and observed.filter(y=>y.target==seen.first().target).len()==1{seen.first().target}
    })
    let destinations=targets.map(t=>if t!=none{primary.position(p=>not p.art and t in references(p.body))})
    let emit(i)={
      show figure:f=>context{
        if f.kind in (image,table) and f.has("label"){pdf.artifact([#metadata((index:i,target:f.label))<education-inline-art>])}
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
        show figure:set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if p.add{heading(level:1)[#words("appendix")]}
        p.content
      }
    }
  }

  if mode=="support"{
    heading-title(lang,primary:true)
    if named{people()}
    supporting()
  }else{
    align(center,text(font:titleface,size:12pt,weight:"bold")[ARTIGO])
    v(12pt)
    if has(g("dossier")){align(center,text(font:titleface,size:11pt,style:"italic",g("dossier")))}
    heading-title("pt",primary:true)
    people()
    abstract("pt")
    for code in languages.filter(x=>x!="pt"){heading-title(code);abstract(code)}
    inline-artwork(s("body"))
    aside("conclusions",words("conclusions"))
    if named{aside("acknowledgements",words("thanks"));aside("funding",words("funding"))}
    if has(slots.bibliography){
      heading(numbering:none,words("refs"))
      align(left,render-bib(slots.bibliography,size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:0pt))
    }
    appendix()
    declarations()
    if named{
      let history=(("Submetido:","received_date"),("Preprint:","preprint_date"),("Aprovado:","accepted_date"),("Editor de seção:","editor"),("DOI:","doi"),("Volume:","volume"),("Ano:","publication_year"),("Artigo:","article_number"))
      for (t,k) in history{if has(g(k)){align(right,text(font:titleface,size:11pt,weight:"bold")[#t #g(k)])}}
    }
    if mode=="complete"{supporting()}
    else if (named and has(s("author-information"))) or has(safe("ethics")) or has(safe("ai-declaration")) or has(s("supplementary")){
      block(width:100%,above:12pt,text(size:10pt,style:"italic",words("notice")))
    }
  }
}
