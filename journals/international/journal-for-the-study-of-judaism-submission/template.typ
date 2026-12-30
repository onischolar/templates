#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:2em))
  show:oni-figures
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let tr(en,fr,de)=if meta.lang_code.starts-with("fr"){fr}else if meta.lang_code.starts-with("de"){de}else{en}
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=if g("line_spacing",d:"one-and-half")=="double"{15.6pt}else{8.7pt}
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set block(spacing:lead)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:2*(lead+12pt),below:lead+12pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:2):set block(above:lead+12pt,below:0pt,sticky:true)
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:3):set block(above:lead+12pt,below:0pt,sticky:true)
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(numbering:none):set block(above:lead,below:lead,sticky:true)
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figure],[Abbildung]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tableau],[Tabelle]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(kind:image):c=>context align(left,[#tr([Figure],[Figure],[Abbildung]) #c.counter.display(c.numbering). #c.body])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:lead)
  show table:set par(leading:lead,first-line-indent:0pt,spacing:lead)
  set table(inset:(x:5pt,y:4pt))
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,first-line-indent:0pt)
  let sec(k,l,numbered:false)=if has(s(k)){if numbered{heading(level:1,l)}else{heading(level:1,numbering:none,outlined:false,l)};s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(left,{set par(justify:false);text(size:14pt,weight:"bold",meta.title)}))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let institutions=people.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(institutions.position(x=>x==u)+1)).join(",")
  let identity()=if named{
    if people.len()>0{
      block(width:100%,align(center,people.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join(", ",last:" and ")))
      for (i,u) in institutions.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      for a in people{
        if has(a.at("address",default:"")) and a.address not in units(a){block([#a.name: #a.address])}
        if has(a.at("present_address",default:"")){block([#tr([Present address],[Adresse actuelle],[Aktuelle Adresse]) (#a.name): #a.present_address])}
        if a.at("corresponding",default:false){block([#text("*")#tr([Correspondence],[Correspondance],[Korrespondenz]): #a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}])}
        if not a.at("corresponding",default:false) and has(a.at("email",default:"")){block([#a.name: #a.email])}
        if has(a.at("orcid",default:"")){let url=if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid};block([#a.name: #link(url)])}
        if has(a.at("note",default:"")){block([#a.name: #a.note])}
      }
    }
    if has(g("correspondence")){block(g("correspondence"))}
    sec("author-note",tr([Author notes],[Notes sur les auteurs],[Anmerkungen zu den Autoren]))
  }
  let front()={title();identity()}
  let refs-section()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Bibliography],[Bibliographie],[Literaturverzeichnis]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let art-source(content,main:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<jsj-fig>])
        if main{block(width:100%,[#if n!=none{[#tr([Figure],[Figure],[Abbildung]) #n. ]}#if p.title!=none{p.title} #tr([Original illustration supplied separately.],[Illustration originale fournie séparément.],[Originalabbildung separat eingereicht.]) #if p.translated!=none{p.translated} #if p.note!=none{p.note} #p.footnotes])}
      }
    }
    show image:i=>{pdf.artifact([#metadata((n:none,body:i,title:none,note:none,translated:none,footnotes:[]))<jsj-fig>]);if main{block(tr([Original illustration supplied separately.],[Illustration originale fournie séparément.],[Originalabbildung separat eingereicht.]))}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:table):f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jsj-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context{if not query(<jsj-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let captured(legends:false)=context{
    for (i,x) in query(<jsj-fig>).map(m=>m.value).enumerate(){
      if legends{
        if x.n!=none or x.title!=none{block(width:100%,[#if x.n!=none{[#tr([Figure],[Figure],[Abbildung]) #x.n. ]}#if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }else{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.n!=none or x.title!=none{block([#if x.n!=none{[#tr([Figure],[Figure],[Abbildung]) #x.n. ]}#if x.title!=none{x.title}])}
        if x.note!=none{block(x.note)}
      }
    }
  }
  let table-source(content,main:false)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<jsj-table>])
        if main{block([#if n!=none{[#tr([Table],[Tableau],[Tabelle]) #n. ]}#if p.title!=none{p.title} #tr([Table supplied separately.],[Tableau fourni séparément.],[Tabelle separat eingereicht.])])}
      }
    }
    show table:x=>pdf.artifact([#metadata((n:none,body:x,title:none,note:none,translated:none,footnotes:[]))<jsj-table>#if main{block(tr([Unnumbered table supplied separately.],[Tableau non numéroté fourni séparément.],[Nicht nummerierte Tabelle separat eingereicht.]))}])
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:image):f=>pdf.artifact([])
      show image:i=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jsj-hidden-note>])}
      content
    }
  }
  let captured-tables()=context{
    for (i,x) in query(<jsj-table>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#if x.n!=none{[#tr([Table],[Tableau],[Tabelle]) #x.n. ]}#if x.title!=none{x.title}])}
      x.body
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let summary()={
    sec("abstract",tr([Abstract],[Résumé],[Zusammenfassung]))
    if meta.keywords_list.len()>0{block([#tr([Keywords],[Mots-clés],[Schlagwörter]): #meta.keywords_list.join(", ")])}
  }
  let body()={s("body");s("tables");s("figures")}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Annexe],[Anhang]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);context block(width:100%,sticky:true,strong([#tr([Appendix],[Annexe],[Anhang]) #counter(heading).display("A"). #h.body]))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(tr([Appendix],[Annexe],[Anhang]))}
    c
  }
  let supplemental()={title();identity();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");sec("supplementary",tr([Supplementary material],[Matériel supplémentaire],[Ergänzungsmaterial]));sec("supplementary-captions",tr([Supplementary captions],[Légendes supplémentaires],[Ergänzende Beschriftungen]))}
  let statement(k,lab)=sec(if named{k}else{k+"-blind"},lab)
  if mode=="cover"{if named{front();sec("cover-letter",tr([Cover letter],[Lettre de soumission],[Anschreiben]));sec("reviewer-suggestions",tr([Reviewer suggestions],[Suggestions d’évaluateurs],[Gutachtervorschläge]))};return}
  if mode=="title"{front();summary();if named{sec("acknowledgements",tr([Acknowledgements],[Remerciements],[Danksagung]));sec("author-contributions",tr([Author contributions],[Contributions des auteurs],[Beiträge der Autoren]));sec("funding",tr([Funding],[Financement],[Förderung]));sec("competing-interests",tr([Competing interests],[Conflits d’intérêts],[Interessenkonflikte]))};return}
  if mode=="supplement"{supplemental();return}
  if mode in ("figures","captions","tables"){
    set page(numbering:none,margin:(top:58.5mm,bottom:58.5mm,left:47.5mm,right:47.5mm))
    set footnote.entry(separator:none)
    if mode=="tables"{table-source(summary());table-source(body());table-source(appendix());counter(footnote).update(0);captured-tables();return}
    art-source(summary());art-source(body());art-source(appendix())
    if mode=="captions"{heading(numbering:none,tr([Figure captions],[Légendes des figures],[Abbildungslegenden]))}
    captured(legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    return
  }
  front()
  let main-content(c)=if mode=="main"{art-source(table-source(c,main:true),main:true)}else{c}
  main-content(summary())
  counter(heading).update(0)
  main-content(body())
  if named{sec("acknowledgements",tr([Acknowledgements],[Remerciements],[Danksagung]));sec("author-contributions",tr([Author contributions],[Contributions des auteurs],[Beiträge der Autoren]))}
  statement("ethics",tr([Ethics],[Éthique],[Ethik]));statement("competing-interests",tr([Conflict of Interest],[Conflits d’intérêts],[Interessenkonflikte]));statement("funding",tr([Funding],[Financement],[Förderung]));statement("data-availability",tr([Data availability],[Disponibilité des données],[Datenverfügbarkeit]));statement("ai-declaration",tr([AI disclosure],[Déclaration d’IA],[KI-Erklärung]))
  if has(s("notes")){block([#tr([Additional note],[Note supplémentaire],[Zusätzliche Anmerkung])#footnote(s("notes"))])}
  main-content(appendix())
  if mode=="main"{
    sec("figure-legends",tr([Additional figure captions],[Légendes supplémentaires],[Weitere Abbildungslegenden]))
    if has(s("supplementary")) or has(s("supplementary-captions")){block(tr([Supplementary material is supplied separately.],[Le matériel supplémentaire est fourni séparément.],[Ergänzungsmaterial wird separat eingereicht.]))}
    if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){block(tr([The cover letter and reviewer information are supplied separately.],[La lettre de soumission et les informations sur les évaluateurs sont fournies séparément.],[Anschreiben und Angaben zu Gutachtern werden separat eingereicht.]))}
  }else{
    sec("figure-legends",tr([Figure captions],[Légendes des figures],[Abbildungslegenden]))
    if has(s("supplementary")) or has(s("supplementary-captions")){pagebreak(weak:true);supplemental()}
    if named{sec("cover-letter",tr([Cover letter],[Lettre de soumission],[Anschreiben]));sec("reviewer-suggestions",tr([Reviewer suggestions],[Suggestions d’évaluateurs],[Gutachtervorschläge]))}
  }
  refs-section()
}
