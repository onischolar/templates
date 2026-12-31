#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"submission")
  let lang=g("manuscript_language",d:"en")
  let labels=(
    en:("Abstract","Keywords","Appendix","References","Acknowledgements","Funding","Author contributions","Conflict of interest","Research ethics","Informed consent","Data availability","AI use","Supplementary material","Table","Figure"),
    fr:("Résumé","Mots-clés","Annexe","Références","Remerciements","Financement","Contributions des auteurs","Conflits d’intérêts","Éthique de la recherche","Consentement éclairé","Disponibilité des données","Utilisation de l’IA","Matériel supplémentaire","Tableau","Figure"),
    es:("Resumen","Palabras clave","Apéndice","Referencias","Agradecimientos","Financiación","Contribuciones de autoría","Conflicto de intereses","Ética de la investigación","Consentimiento informado","Disponibilidad de datos","Uso de IA","Material suplementario","Tabla","Figura"),
    de:("Zusammenfassung","Schlüsselwörter","Anhang","Literaturverzeichnis","Danksagung","Förderung","Autorenbeiträge","Interessenkonflikt","Forschungsethik","Einwilligung","Datenverfügbarkeit","KI-Nutzung","Ergänzungsmaterial","Tabelle","Abbildung"),
  ).at(lang,default:("Abstract","Keywords","Appendix","References","Acknowledgements","Funding","Author contributions","Conflict of interest","Research ethics","Informed consent","Data availability","AI use","Supplementary material","Table","Figure"))
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1.1",..n.pos())}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(outlined:false,bookmarked:false)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure(supplement:labels.at(13))
  show figure.where(kind:image):set figure(supplement:labels.at(14))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let sec(k,h)=if has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,{set par(first-line-indent:0pt);align(center,strong(meta.title))})}
  let identity()=if named{
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,[#strong(a.name)#if a.at("corresponding",default:false){super("*")}#if units.len()>0{[: #units.join("; ")]}])
      for k in ("department","location","address","email","phone","orcid","present_address","note"){let v=a.at(k,default:"");if has(v){block(v)}}
    }
    s("author-details");s("author-note")
  }
  let abstract()={sec("abstract",labels.at(0));if meta.keywords_list.len()>0{block([#strong(labels.at(1)+":") #meta.keywords_list.join("; ")])}}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false,labels.at(3))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let statements()={
    if named{sec("acknowledgements",labels.at(4))}
    for (i,k) in ("funding","author-contributions","conflicts","ethics","consent","data-availability","ai-disclosure").enumerate(){sec(if named{k}else{k+"-blind"},labels.at(5+i))}
  }
  if mode=="title"{title();identity();if has(g("word_count")){block([#g("word_count")])};return}
  if mode=="supplement"{title();sec("supplement",labels.at(12));return}
  title();identity();abstract();s("body");s("tables");s("figures");statements()
  if has(s("appendix")){heading(numbering:none,labels.at(2));{set heading(numbering:none);s("appendix")}}
  refs()
  if mode=="complete"{sec("supplement",labels.at(12))}
  else if has(s("supplement")){block((en:"Supplementary material is supplied separately.",fr:"Le matériel supplémentaire est fourni séparément.",es:"El material suplementario se entrega por separado.",de:"Ergänzungsmaterial wird separat bereitgestellt.").at(lang))}
}
