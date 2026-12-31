#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let tr(en,fr,de)=if meta.lang_code.starts-with("fr"){fr}else if meta.lang_code.starts-with("de"){de}else{en}
  let labels=(
    "Abstract":("Résumé","Zusammenfassung"),"Keywords":("Mots-clés","Schlüsselwörter"),"Bibliography":("Bibliographie","Literaturverzeichnis"),"Abbreviations":("Abréviations","Abkürzungen"),
    "Author biography":("Notice biographique","Biografische Angabe"),"Acknowledgements":("Remerciements","Danksagung"),"Author contributions":("Contributions des auteurs","Autorenbeiträge"),"Funding":("Financement","Förderung"),
    "Competing interests":("Conflits d’intérêts","Interessenkonflikte"),"Ethics":("Éthique","Ethik"),"Data availability":("Disponibilité des données","Datenverfügbarkeit"),"AI disclosure":("Déclaration relative à l’IA","KI-Erklärung"),
    "Figure captions":("Légendes des figures","Abbildungslegenden"),"Table captions":("Titres des tableaux","Tabellenüberschriften"),"Additional figure captions":("Légendes de figures supplémentaires","Weitere Abbildungslegenden"),"Table notes":("Notes des tableaux","Tabellenanmerkungen"),
    "Supplementary material":("Documents complémentaires","Ergänzungsmaterial"),"Permissions":("Autorisations","Genehmigungen"),"Appendix":("Annexe","Anhang"),"Figure":("Figure","Abbildung"),"Table":("Tableau","Tabelle"),
    "Description not supplied.":("Description non fournie.","Beschreibung fehlt.")
  )
  let label(k)=if k in labels{tr(k,..labels.at(k))}else{k}
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure.caption(separator:[ ])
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
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:3pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode=="artwork"
  show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(x=>x.value==e.note.location()){e}}
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,label(t));s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,label("Bibliography"))
      section("Abbreviations","abbreviations")
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity(ack:false)=if named{
    set par(first-line-indent:0pt)
    for (idx,a) in people.enumerate(){
      block(width:100%,[#strong(a.name)#if idx==0 and ack and present("acknowledgements"){footnote(numbering:_=>"*",s("acknowledgements"))}])
      for u in a.affiliation_list.map(u=>u.name).filter(has).dedup(){block(u)}
      for k in ("address","email","orcid","present_address","note"){
        if has(a.at(k,default:"")){block(if k=="present_address"{[#tr("Present address","Adresse actuelle","Aktuelle Adresse"): #a.at(k)]}else{a.at(k)})}
      }
    }
    if ack and people.len()==0 and present("acknowledgements"){block([#label("Acknowledgements")#footnote(numbering:_=>"*",s("acknowledgements"))])}
  }
  let abstract()={
    if present("abstract"){block(sticky:true,strong(label("Abstract")));{set text(lang:"en");s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block([#label("Keywords"): #meta.keywords_list.join(" – ")])}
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
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[#label("Table") #n #tr("at the end of the manuscript","à la fin du manuscrit","am Ende des Manuskripts")\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(left,[(#tr("Fig.","Fig.","Abb.") #n #tr("here","ici","hier"))]))}
        }
      }else if not source-only{f}
    }
    show image:i=>if images{
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:[],supplement:label("Figure"),alt:i.at("alt",default:none),alt-values:()))<submission-art>])
      if not source-only{block(tr([Uncaptioned illustration at the end of the manuscript.],[Illustration sans légende à la fin du manuscrit.],[Abbildung ohne Legende am Ende des Manuskripts.]))}
    }else if not source-only{i}
    if tables or source-only{
      show table:t=>if tables{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:label("Table"),alt:none,alt-values:()))<submission-art>#if not source-only{block(width:100%,above:6pt,below:6pt,align(center,tr([Uncaptioned table at the end of the manuscript.],[Tableau sans titre à la fin du manuscrit.],[Tabelle ohne Titel am Ende des Manuskripts.])))}])
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0{pagebreak(weak:true);heading(numbering:none,if kind==image{label("Figure captions")}else{label("Table captions")})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:if captions-only{lead}else{6pt},below:if captions-only{lead}else{5pt},sticky:kind==table,[#r.supplement #r.n #if r.title!=none{r.title}])}
      if captions-only{caption}else if kind==table{caption;r.body}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{number-text(r.supplement)+" "+if r.n==none{""}else{str(r.n)}})
          show figure.where(kind:image):set figure(supplement:r.supplement)
          if r.n==none{align(center,r.body)}else{oni-figure(r.body,kind:image,caption:if mode=="manuscript"{none}else{r.title})}
          if mode=="manuscript" and r.n!=none{block([#r.supplement #r.n])}
        }
      }else{caption}
      if not (kind==image and artwork and mode in ("manuscript","complete")){if r.translated!=none{block(r.translated)};if r.note!=none{block(r.note)};if r.footnotes!=none{r.footnotes}}
    }
  }
  let main-text()={abstract();s("body");s("tables");s("figures");appendix()}
  let statements()={
    if named{section("Funding","funding");section("Author contributions","author-contributions")}
    for (k,l) in (("conflicts","Competing interests"),("ethics","Ethics"),("data-availability","Data availability"),("ai-use","AI disclosure")){section(l,if named{k}else{k+"-blind"})}
    if present("notes"){block([#tr("Additional note","Note complémentaire","Weitere Anmerkung")#footnote(s("notes"))])}
  }
  if mode=="title"{title();identity(ack:true);abstract();if named{section("Author biography","biography");section("Funding","funding");section("Author contributions","author-contributions")};return}
  if mode=="artwork"{capture(main-text(),source-only:true,tables:false,images:true);deferred(image,artwork:true);return}
  if mode=="supplement"{heading(numbering:none,label("Supplementary material"));s("supplement");s("supplementary");return}
  title();identity(ack:mode=="complete")
  if mode=="complete"{counter(footnote).update(0)}
  if named and mode=="manuscript" and present("acknowledgements"){block(tr([Acknowledgements accompany the separate title page.],[Les remerciements figurent sur la page de titre séparée.],[Die Danksagung steht auf dem gesonderten Titelblatt.]))}
  if mode=="complete"{main-text()}else{capture(main-text(),tables:true,images:true)}
  statements()
  if mode=="manuscript"{deferred(table);deferred(image,artwork:true)}
  refs()
  section("Table notes","table-legends")
  if mode=="complete"{section("Supplementary material","supplement");s("supplementary");if named{section("Author biography","biography")}}
  else if present("supplement") or present("supplementary"){block(tr([Supplementary material is supplied separately.],[Les documents complémentaires sont fournis séparément.],[Ergänzungsmaterial wird gesondert vorgelegt.]))}
  if named and mode=="manuscript" and present("biography"){block(tr([Author biography accompanies the title page.],[La notice biographique figure sur la page de titre.],[Die biografische Angabe steht auf dem Titelblatt.]))}
  if named{section("Permissions","permissions")}
  if mode=="manuscript"{deferred(image,captions-only:true)}
  section("Additional figure captions","figure-legends")
}
