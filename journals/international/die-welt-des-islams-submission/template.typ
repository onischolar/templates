#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let tr(en,fr,de,es,it)=if meta.lang_code.starts-with("fr"){fr}else if meta.lang_code.starts-with("de"){de}else if meta.lang_code.starts-with("es"){es}else if meta.lang_code.starts-with("it"){it}else{en}
  let labels=(
    "Bibliography":("Bibliographie","Literaturverzeichnis","Bibliografía","Bibliografia"),"Keywords":("Mots-clés","Schlüsselwörter","Palabras clave","Parole chiave"),
    "Acknowledgements":("Remerciements","Danksagung","Agradecimientos","Ringraziamenti"),"Funding":("Financement","Förderung","Financiación","Finanziamento"),"Author contributions":("Contributions des auteurs","Autorenbeiträge","Contribuciones de autoría","Contributi degli autori"),
    "Competing interests":("Conflits d’intérêts","Interessenkonflikte","Conflictos de intereses","Conflitti di interesse"),"Ethics":("Éthique","Ethik","Ética","Etica"),"Data availability":("Disponibilité des données","Datenverfügbarkeit","Disponibilidad de datos","Disponibilità dei dati"),"AI disclosure":("Déclaration relative à l’IA","KI-Erklärung","Declaración de uso de IA","Dichiarazione IA"),
    "Figure captions":("Légendes des figures","Abbildungslegenden","Pies de figuras","Didascalie"),"Additional figure captions":("Légendes supplémentaires","Weitere Abbildungslegenden","Pies de figuras adicionales","Didascalie aggiuntive"),"Table notes":("Notes des tableaux","Tabellenanmerkungen","Notas de tablas","Note delle tabelle"),
    "Supplementary material":("Documents complémentaires","Ergänzungsmaterial","Material suplementario","Materiale supplementare"),"Permissions":("Autorisations","Genehmigungen","Permisos","Autorizzazioni"),"Appendix":("Annexe","Anhang","Apéndice","Appendice"),"Figure":("Figure","Abbildung","Figura","Figura"),"Table":("Tableau","Tabelle","Tabla","Tabella"),
    "Abbreviations":("Abréviations","Abkürzungen","Abreviaturas","Abbreviazioni"),"Description not supplied.":("Description non fournie.","Beschreibung fehlt.","Descripción no proporcionada.","Descrizione non fornita.")
  )
  let label(k)=if k in labels{tr(k,..labels.at(k))}else{k}
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=8.7pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:false),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13.8pt,below:6pt,sticky:true)
  show heading.where(level:2):set block(above:13.8pt,below:0pt)
  show heading.where(level:3):set block(above:13.8pt,below:0pt)
  show heading.where(level:4):set block(above:13.8pt,below:0pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure(supplement:label("Table"))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:label("Figure"))
  show image.where(alt:none):set image(alt:label("Description not supplied."))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:8.7pt,indent:0pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,label(t));s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:13.8pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    let full=mode=="complete"
    if full and (present("bibliography") or present("bib_manual")){
      heading(numbering:none,label("Bibliography"))
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}else{s("bib_manual")}
    }else if present("bib_manual"){heading(numbering:none,if meta.lang_code=="en"{[Author-supplied references]}else{label("Bibliography")});s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,align(center,a.name))
      for u in a.affiliation_list.map(u=>u.name).filter(has).dedup(){block(width:100%,align(center,u))}
      for k in ("address","email","orcid","present_address","note"){
        if has(a.at(k,default:"")){block(width:100%,align(center,a.at(k)))}
      }
    }
  }
  let abstract()={
    let parts=(s("abstract"),s("abstract-en")).filter(has).dedup()
    if parts.len()>0{block(width:100%,sticky:true,align(center,strong(tr([Abstract],[Résumé],[Zusammenfassung],[Resumen],[Riassunto]))));{set par(first-line-indent:0pt);parts.join(parbreak())}}
    if meta.keywords_list.len()>0{block(width:100%,[#label("Keywords"): #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){ context {
    let save-h=counter(heading).get()
    let save-i=counter(figure.where(kind:image)).get()
    let save-t=counter(figure.where(kind:table)).get()
    let save-e=counter(math.equation).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:label("Appendix"))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(label("Appendix"))}
    c;parbreak()
    counter(heading).update(save-h)
    counter(figure.where(kind:image)).update(save-i)
    counter(figure.where(kind:table)).update(save-t)
    counter(math.equation).update(save-e)
  }}
  let art-source(content,main:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<wdi-fig>])
        if main{block(width:100%,[(#tr("Fig.","Fig.","Abb.","Fig.","Fig.") #n #tr("here","ici","hier","aquí","qui"))])}
      }
    }
    show image:i=>{pdf.artifact([#metadata((n:none,body:i,title:none,note:none,translated:none,footnotes:[]))<wdi-fig>]);if main{block(tr([Original illustration supplied separately.],[Illustration originale fournie séparément.],[Originalabbildung separat eingereicht.],[Ilustración original entregada por separado.],[Illustrazione originale fornita separatamente.]))}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:table):f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<wdi-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context{if not query(<wdi-hidden-note>).any(m=>m.value==f.note.location()){let loc=f.note.location();set par(first-line-indent:0pt);h(.5in);link(loc,numbering("1",..counter(footnote).at(loc)));h(.35em);f.note.body}}
  let captured(legends:false)=context{
    for (i,x) in query(<wdi-fig>).map(m=>m.value).enumerate(){
      if legends{
        if x.n!=none or x.title!=none{block(width:100%,[#if x.n!=none{[#label("Figure") #x.n. ]}#if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }else{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.n!=none or x.title!=none{block([#if x.n!=none{[#label("Figure") #x.n. ]}#if x.title!=none{x.title}])}
        if x.note!=none{block(x.note)}
      }
    }
  }
  let body()={abstract();s("body");s("tables");s("figures");appendix()}
  let statements(complete:false)={
    if named{
      if complete{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author contributions","author-contributions")}
      else if present("acknowledgements") or present("funding") or present("author-contributions"){block(tr([Author acknowledgements and identifying information are supplied on the separate title page.],[Les remerciements et informations identifiantes figurent sur la page de titre séparée.],[Danksagung und identifizierende Angaben stehen auf dem separaten Titelblatt.],[Los agradecimientos y datos de identificación se proporcionan en la portada separada.],[Ringraziamenti e informazioni identificative sono forniti nel frontespizio separato.]))}
    }
    for (k,l) in (("conflicts","Competing interests"),("ethics","Ethics"),("data-availability","Data availability"),("ai-use","AI disclosure")){section(l,if named{k}else{k+"-blind"})}
    if present("notes"){block([#tr("Additional note","Note complémentaire","Weitere Anmerkung","Nota adicional","Nota aggiuntiva")#footnote(s("notes"))])}
  }
  if mode=="cover"{title();identity();if named{s("cover-letter")};return}
  if mode=="title"{title();identity();abstract();if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author contributions","author-contributions")};return}
  if mode=="artwork"{art-source(body());captured();return}
  if mode=="supplement"{heading(numbering:none,label("Supplementary material"));s("supplement");s("supplementary");return}
  title();identity()
  if mode=="complete"{body()}else{art-source(body(),main:true)}
  statements(complete:mode=="complete")
  section("Abbreviations","abbreviations")
  refs()
  section("Table notes","table-legends")
  if mode=="complete"{section("Supplementary material","supplement");s("supplementary")}
  else if present("supplement") or present("supplementary"){block(tr([Supplementary material is supplied separately.],[Les documents complémentaires sont fournis séparément.],[Ergänzungsmaterial wird gesondert vorgelegt.],[El material complementario se entrega por separado.],[Il materiale supplementare viene fornito separatamente.]))}
  if named{section("Permissions","permissions")}
  if mode=="complete" and named{section("Cover letter","cover-letter")}else if named and present("cover-letter"){block(tr([The cover letter is supplied separately.],[La lettre de soumission est fournie séparément.],[Das Anschreiben wird separat eingereicht.],[La carta se entrega por separado.],[La lettera è fornita separatamente.]))}
  if mode!="complete"{context if query(<wdi-fig>).any(m=>m.value.n!=none or has(m.value.title) or has(m.value.note) or has(m.value.translated) or has(m.value.footnotes)){pagebreak(weak:true);heading(numbering:none,label("Figure captions"));captured(legends:true)}}
  section("Additional figure captions","figure-legends")
}
