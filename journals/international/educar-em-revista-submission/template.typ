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
  let face=("Times New Roman",)+latin-serif
  let accent=rgb("#632423")
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right,
    header:context pdf.artifact({
      set text(font:face,size:8pt,fill:accent)
      if counter(page).get().first()==1{
        place(top+left,dx:-25mm,block(width:210mm,fill:rgb("#a6332d"),inset:(x:25mm,y:4pt),align(left,text(fill:white,weight:"bold",size:12pt)[EDUCAR EM REVISTA])))
      }else if named and a.len()>0{
        let names=a.map(x=>x.name).join("; ")
        let tokens=meta.title.split(" ")
        let short=if has(g("short_title")){g("short_title")}else if tokens.len()>8{tokens.slice(0,8).join(" ")+"…"}else{meta.title}
        align(left,[#names — #short])
      }
    }),footer:context{
      set text(font:face,size:10pt,fill:accent)
      if named and (has(g("volume")) or has(g("publication_year")) or has(g("article_number"))){
        align(left,[Educar em Revista, Curitiba#if has(g("volume")){[, v. #g("volume")]}#if has(g("article_number")){[, #g("article_number")]}#if has(g("publication_year")){[, #g("publication_year")] }])
      }
      align(right,counter(page).display("1"))
      line(length:100%,stroke:1.2pt+rgb("#a6332d"))
    })
  set text(font:face,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",fill:accent)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:20.7pt,below:12pt,sticky:true)
  
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  show figure.where(kind:table):set figure(supplement:words("table"))
  show figure.where(kind:image):set figure(supplement:words("figure"))
  set figure.caption(position:top,separator:[ : ])
  set figure(gap:4pt)
  show:oni-figures.with(layout:p=>{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
    let cap=(if p.number!=none{strong(p.number)}else{[]})+(if p.number!=none and p.title!=none{[: ]}else{[]})+if p.title!=none{p.title}else{[]}
    if has(cap){block(width:100%,above:8pt,below:5pt,sticky:true,align(center,strong(cap)))}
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
    (if code==lang{meta.keywords_list+translated}else{translated}).filter(x=>x!="").dedup().map(k=>if k.clusters().len()>0 {upper(k.clusters().first())+k.clusters().slice(1).join("")}else{k}).join(". ")
  }
  let languages=("pt","en","es","fr","de","it")
  let heading-title(code,primary:false)=if has(title(code)){
    block(width:100%,above:6pt,below:10pt,sticky:true,align(left,text(font:face,size:if primary{12pt}else{12pt},weight:"bold",style:if primary{"normal"}else{"italic"},fill:accent,[#title(code)#if primary and code=="pt" and named and mode!="support" and has(s("funding")){footnote(s("funding"))}])))
  }
  let abstract(code)={
    let v=abs(code);let k=keywords(code)
    if has(v) or has(k){
      set text(lang:code,size:11pt)
      set par(first-line-indent:0pt,leading:1.65pt,spacing:4pt,justify:true)
      if has(v){block(width:100%,above:12pt,below:6pt,sticky:true,align(center,text(size:12pt,fill:accent,weight:"bold",labels.at(code))));v;parbreak()}
      if has(k){block(width:100%,above:6pt,below:6pt)[#strong(keys.at(code)) #k#if not k.ends-with("."){[.]}]}
    }
  }
  let people()=if named{
    for (i,x) in a.enumerate(){
      set text(font:face,size:11pt)
      set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
      align(right,[#strong(x.name)#if x.affiliation_list.len()>0{footnote(x.affiliation_list.map(u=>u.name).join("; "))}])
      let details=(x.at("email",default:""),if has(x.at("orcid",default:"")){[ORCID: #link("https://orcid.org/"+x.orcid,x.orcid)]}else{[]}).filter(has)
      if details.len()>0{align(right,text(size:10pt,details.join([ — ])))}
    }
  }
  let declarations()={
    let values=((words("contribution"),if named{s("author-contributions")}else{none}),(words("funding"),if named{s("funding")}else{none}),(words("data"),safe("data-availability")),(words("conflict"),safe("competing-interests")))
    let details=(("Editor(es)/a(s) responsáveis:","editor"),("Revisor(a):","reviewer"),("Tradutor(a):","translator"),("Recebido:","received_date"),("Aprovado:","accepted_date"))
    let citation=named and has(g("publication_year")) and has(g("volume")) and has(g("article_number"))
    if values.any(x=>has(x.last())) or (named and details.any(x=>has(g(x.last())))) or citation{
      block(width:100%,inset:6pt,stroke:.5pt,{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:1.5pt,spacing:4pt,justify:false)
        for (label,v) in values{if has(v){field(label+":",v)}}
        if named{
          for (label,k) in details{field(label,g(k))}
          if citation{field([Como citar este artigo:],[#a.map(x=>x.name).join("; "). #meta.title. Educar em Revista, Curitiba, v. #g("volume"), #g("article_number"), #g("publication_year"). #if has(g("doi")){link("https://doi.org/"+g("doi"),g("doi"))}])}
        }
      })
    }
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
    if named and has(g("doi")){align(right,text(size:10pt,link("https://doi.org/"+g("doi"),g("doi"))))}
    if has(g("dossier")){block(width:100%,{set par(first-line-indent:0pt);align(left,text(style:"italic",g("dossier")))});v(6pt)}
    heading-title("pt",primary:true)
    for code in languages.filter(x=>x!="pt"){heading-title(code)}
    people()
    for code in languages{abstract(code)}
    inline-artwork(s("body"))
    aside("conclusions",words("conclusions"))
    if named{aside("acknowledgements",words("thanks"));}
    if has(slots.bibliography){
      heading(numbering:none,words("refs"))
      align(left,render-bib(slots.bibliography,size:11pt,leading:1.65pt,entry-spacing:12.65pt,hanging-indent:0pt))
    }
    appendix()
    declarations()
    if mode=="complete"{supporting()}
    else if (named and has(s("author-information"))) or has(safe("ethics")) or has(safe("ai-declaration")) or has(s("supplementary")){
      block(width:100%,above:12pt,text(size:10pt,style:"italic",words("notice")))
    }
  }
}
