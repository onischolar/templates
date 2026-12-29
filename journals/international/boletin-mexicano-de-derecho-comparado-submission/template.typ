#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let es=code=="es"
  let tr(a,b,c:none,d:none)=if code=="es"{a}else if code=="pt" and c!=none{c}else if code=="fr" and d!=none{d}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let mode=m("document_mode",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name))
  let split-images=mode=="main" and m("figure_placement",d:"separate")=="separate"
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:0.5in,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:18pt,below:8.7pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"normal",weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],c:[Figura],d:[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table],c:[Tabela],d:[Tableau]),numbering:"I")
  show figure.where(kind:table):set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show figure.caption.where(kind:table):set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show: oni-figures
  show quote.where(block:true):q=>block(width:100%,inset:(left:0.5in),above:12pt,below:12pt,{set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt);q.body;if q.attribution!=none{align(right,[— #q.attribution])}})
  let field(label,c)=if has(c){heading(numbering:none,label);c;parbreak()}
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let title-for(k)=if k==code{m("title")}else if k=="es"{m("title_es")}else if k=="en"{m("title_en")}else{""}
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let keys-for(k)=if k==code{meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else if k=="en"{meta.keywords_en_list.join("; ")}else{""}
  let titles()={
    set par(first-line-indent:0pt)
    for k in (code,"es","en").dedup(){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,above:6pt,below:12pt,align(center,strong(t)))}
    }
  }
  let identities()=if not blind{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")) and (people.len()==1 or a.at("corresponding",default:false)){block(width:100%)[#tr([Correo de correspondencia:],[Correspondence:]) #a.email]}
      if has(a.at("orcid",default:"")){block(width:100%,a.orcid)}
    }
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    let parts=(
      ("objective",[Objetivo],[Objective]),
      ("design",[Diseño, metodología o aproximación],[Design, methodology or approach]),
      ("results",[Resultados],[Results]),
      ("limitations",[Limitaciones del estudio o implicaciones],[Study limitations or implications]),
      ("originality",[Originalidad o valor],[Originality or value]),
      ("findings",[Hallazgos o conclusiones],[Findings or conclusions])
    )
    for k in (code,"es","en").dedup(){
      let c=abs-for(k)
      let filled=parts.any(p=>has(s("abstract-"+k+"-"+p.at(0))))
      if has(c) or filled{
        heading(numbering:none,outlined:false,if k=="es"{[Resumen]}else{[Abstract]})
        if has(c){c;parbreak()}
        for p in parts{
          let v=s("abstract-"+k+"-"+p.at(0))
          if has(v){block(width:100%)[#strong(if k=="es"{p.at(1)}else{p.at(2)}): #v]}
        }
      }
      let kl=if k=="es"{[Palabras clave:]}else{[Keywords:]}
      if has(keys-for(k)){block(width:100%)[#strong(kl) #keys-for(k)]}
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(numbering:none,tr([Referencias],[References]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:8.7pt,entry-spacing:8.7pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix],c:[Apêndice],d:[Annexe]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix],c:[Apêndice],d:[Annexe]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.I",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }

  let sign()={v(24pt);block(width:45%,line(length:100%,stroke:0.7pt));block(width:100%,tr([Nombre y firma],[Name and signature]))}
  let declarations()={
    titles()
    if not blind{
      identities()
      if has(m("responsible_author")){block(width:100%)[#strong(tr([Autor responsable:],[Signing author:])) #m("responsible_author")]}
      field(tr([Declaratoria de originalidad y no duplicidad],[Originality declaration]),s("originality-statement"))
      if has(s("originality-statement")){sign()}
      field(tr([Carta de autorización de edición],[Publication authorisation]),s("publication-authorisation"))
      if has(s("publication-authorisation")){sign()}
    }
  }
  let front()={titles();identities();abstracts()}
  let funding=if has(s("funding")){s("funding")}else if m("no_funding",d:false){tr([Las autoras o autores no recibieron ningún patrocinio para llevar a cabo este estudio-artículo.],[The authors received no sponsorship to conduct this study.])}
  let body()={
    field(tr([Objetivos, planteamiento del problema y metodología],[Objectives, research problem and methodology]),s("introduction"))
    s("body")
    field(tr([Conclusiones],[Conclusions]),s("conclusions"))
    s("figures")
    s("tables")
    refs()
    appendix()
    if not blind{
      field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding]),funding)
    }else if has(s("funding-blind")){field(tr([Financiamiento],[Funding]),s("funding-blind"))}
    else if m("no_funding",d:false) and not has(s("funding")){field(tr([Financiamiento],[Funding]),funding)}
    field(tr([Conflicto de intereses],[Conflict of interest]),safe("conflict-of-interest"))
    field(tr([Contribuciones de autoría (CRediT)],[Author contributions (CRediT)]),safe("author-contributions"))
    if not blind and (has(s("originality-statement")) or has(s("publication-authorisation")) or has(m("responsible_author"))){block(width:100%,tr([Las cartas firmadas se incluyen en la exportación de declaraciones.],[Signed letters are available in the Signed declarations export.]))}
  }
  let art(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let label=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((label:label,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<rmcps-art>])
    if split-images{block(width:100%)[[#f.supplement #label. #data.title — #tr([Insertar aquí; la imagen figura en la exportación independiente de imágenes.],[Insert here; the image is in the Separate figures export.])]]}
  }
  let capture(c,source-only:false)={
    show figure.where(kind:image):art
    if source-only{
      show figure.where(kind:table):none
      show table:none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(c)
    }else{c}
  }
  set footnote.entry(separator:none) if mode=="artwork"
  show footnote.entry:e=>context if mode!="artwork" or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  if mode=="title-page"{titles();identities()}
  else if mode=="declarations"{declarations()}
  else if mode=="complete"{front();body()}
  else if mode=="main"{front();if split-images{capture(body())}else{body()}}
  else{
    block(width:100%,sticky:true,below:8pt,strong(meta.title))
    capture({s("introduction");s("body");s("conclusions");s("figures");s("tables");appendix()},source-only:true)
    context{
      for (i,p) in query(<rmcps-art>).map(x=>x.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        align(center,p.body)
        if has(p.title) or has(p.label){block(width:100%,sticky:true,above:6pt,[#strong[#p.supplement #p.label.] #p.title])}
        if has(p.translated){p.translated}
        if has(p.note){p.note}
        if has(p.footnotes){p.footnotes}
      }
    }
  }
}
