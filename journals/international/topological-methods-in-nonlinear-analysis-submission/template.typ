#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let key(k)=if named{k}else{k+"-blind"}
  let mode=m("document_part",d:"main")
  let venue="Topological Methods in Nonlinear Analysis"
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=a in marked or (marked.len()==0 and fallback==a)
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  let language=meta.at("lang_code",default:"en").split("-").first()
  let fr=language=="fr"
  let de=language=="de"
  let L(en,f,d)=if fr{f}else if de{d}else{en}
  set page(paper:"a4",margin:(x:4.4cm,top:5.3cm,bottom:4.4cm),numbering:"1",number-align:bottom+center,header:context{
    let n=counter(page).get().first()
    if n>1{
      let rt=if calc.odd(n) or not named{m("short_title",d:meta.title)}else if has(m("running_authors")){m("running_authors")}else{people.map(a=>a.name).join(" — ")}
      align(center,text(size:9pt,rt))
    }
  })
  set text(font:("Latin Modern Roman",)+latin-serif,size:10pt,lang:language,top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:3pt,first-line-indent:15pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:1):set block(width:100%,above:14pt,below:8pt,sticky:true)
  show heading.where(level:2).or(heading.where(level:3)):h=>context{strong([#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#h.body. ])}
  show heading.where(level:4).or(heading.where(level:5)):set heading(numbering:none)
  let shared=counter("tmna-statements")
  let statement=figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"algorithm"))
  show heading.where(level:1):h=>{if h.numbering!=none{shared.update(0);counter(math.equation).update(0)};block(width:100%,sticky:true,align(center,[#if h.numbering!=none{[#context counter(heading).display(h.numbering) ]}#h.body]))}
  show statement:set figure(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,shared.get().first())))
  let step-statement(x)={
    if x.func()==figure and x.kind in ("theorem","lemma","proposition","corollary","definition","example","remark","algorithm"){shared.step()}
    x
  }
  let number-statements(doc)=if has(doc){for x in doc.at("children",default:(doc,)){step-statement(x)}}
  show figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary")):f=>{
    set text(style:"italic");show strong:set text(style:"normal");f
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.75pt,spacing:3pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:L("Figure","Figure","Abbildung"))
  show figure.where(kind:table):set figure(supplement:L("Table","Tableau","Tabelle"))
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first(default:0)),n),number-align:left)
  let table-notes(body)=context{
    let start=here()
    counter("tmna-table-note").update(0)
    {
      show footnote:f=>{
        counter("tmna-table-note").step()
        context{let mark=numbering("a",counter("tmna-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<tmna-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<tmna-table-note>).after(start).before(here()))
      for x in ns{block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<tmna-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(center,text(size:10pt,[#strong([#p.number.]) #p.title#if p.title!=none and not plain(p.title).ends-with("."){[.]}])));if p.translated!=none{block(text(size:10pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(4pt,weak:true)}
    if p.kind==table{table-notes(p.body)}else{p.body}
    if not p.above{v(4pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let part(label,k)=if present(k){heading(numbering:none,label);number-statements(s(k));parbreak()}
  let title()={
    block(width:100%,below:14pt,align(center,text(size:11pt,weight:"bold",upper(meta.title))))
    if has(m("subtitle")){block(width:100%,below:8pt,align(center,text(size:12pt,m("subtitle"))))}
  }
  let authors-top()=if named{
    block(width:100%,below:12pt,align(center,smallcaps(people.map(a=>a.name).join(" — "))))
  }
  let contact()=if named{
    for a in people{
      let fields=units(a)+("department","location","address","present_address").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,[#smallcaps(a.name)#if corr(a){[ (#L("Corresponding author","Auteur correspondant","Korrespondenzautor"))]}#if fields.len()>0{[, #fields.dedup().join(", ")]}])
      if has(a.at("email",default:"")){block([#L("E-mail","Courriel","E-Mail"): #a.email])}
      v(6pt)
    }
  }
  let front()={
    set par(first-line-indent:0pt,justify:false)
    line(length:100%,stroke:.5pt);v(5pt);block(text(size:8pt,venue));v(38pt);title();v(15pt);authors-top();v(16pt);align(center,line(length:3cm,stroke:.5pt));v(20pt)
    place(bottom+left,float:true,clearance:5pt,block(width:100%,{
      set text(size:9pt);set par(first-line-indent:0pt,spacing:3pt,leading:3pt)
      line(length:4cm,stroke:.5pt)
      if has(m("msc")){[#emph(L("2020 Mathematics Subject Classification.","Classification mathématique 2020.","Mathematik-Sachklassifikation 2020.")) #m("msc")];parbreak()}
      if meta.keywords_list.len()>0{[#emph(L("Key words and phrases.","Mots-clés.","Schlüsselwörter.")) #meta.keywords_list.join("; ")];parbreak()}
      if named and present("acknowledgements"){s("acknowledgements");parbreak()}
      if present(key("source-note")){s(key("source-note"));parbreak()}
    }))
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present){pad(x:12pt,block(width:100%,{
      set text(size:9pt);set par(first-line-indent:0pt,justify:true)
      [#smallcaps(L("Abstract.","Résumé.","Zusammenfassung.")) #for k in ab{if present(k){number-statements(s(k));parbreak()}}]
    }))}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,align(center,L("References","Références","Literatur")))
    if present("bibliography"){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:3pt,hanging-indent:16pt)}else{s("bib_manual")}
  }
  let declarations()={
    for (label,k) in ((L("Author contributions","Contributions des auteurs","Autorenbeiträge"),"author-contributions"),(L("Competing interests","Conflits d’intérêts","Interessenkonflikte"),"competing-interests"),(L("Funding","Financement","Förderung"),"funding"),(L("Data availability","Disponibilité des données","Datenverfügbarkeit"),"data-availability"),(L("Ethics","Éthique","Ethik"),"ethics"),(L("Consent","Consentement","Einwilligung"),"consent"),(L("Materials availability","Disponibilité du matériel","Materialverfügbarkeit"),"materials-availability"),(L("Code availability","Disponibilité du code","Codeverfügbarkeit"),"code-availability")){if present(key(k)){part(label,key(k))}}
    if named and people.any(a=>has(a.at("orcid",default:""))){heading(numbering:none)[ORCID iDs];for a in people{if has(a.at("orcid",default:"")){block([#a.name: #if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}])}}}
  }
  let body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Methodology],[Méthodes],[Matériel et méthodes],[Methoden],[Material und Methoden]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if present(key("ai-declaration")){heading(level:2,numbering:none,L("AI use declaration","Déclaration d’utilisation de l’IA","Erklärung zur KI-Nutzung"));s(key("ai-declaration"));parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};step-statement(x)}
    if stop==none{ai()}
  },levels:(2,3,4,5))
  let appendix()=if present("appendix"){{
    counter(heading).update(0);shared.update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:L("Appendix","Annexe","Anhang"))
    show statement:set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,shared.get().first())))
    show heading.where(level:1):h=>{shared.update(0);block(width:100%,sticky:true,strong([#L("Appendix","Annexe","Anhang") #counter(heading).display(h.numbering). #h.body]))}
    number-statements(s("appendix"))
  }}
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  if mode=="figures"{
    {
      show figure:f=>context{
        if f.kind==image{
          let p=oni-parts(f)
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
          pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<tmna-art>])
        }
      }
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact({for k in ("body","figures","tables","appendix"){only-art(s(k))}})
    }
    context for (i,r) in query(<tmna-art>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#r.supplement #r.n. #if r.title!=none{r.title}])}
      r.body
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
    part(L("Figure legends","Légendes des figures","Abbildungslegenden"),"figure-legends");return
  }
  let supplement()={
    title();block(venue);authors-top();contact();heading(numbering:none,L("Supplementary material","Matériel supplémentaire","Ergänzungsmaterial"))
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    number-statements(s("supplement"));part(L("Supplementary captions","Légendes supplémentaires","Ergänzende Legenden"),"supplementary-caption")
  }
  if mode=="cover"{title();authors-top();contact();if named{part(L("Cover letter","Lettre de soumission","Begleitschreiben"),"cover-letter")};return}
  if mode=="supplement"{supplement();refs();return}
  front();counter(footnote).update(0)
  part(L("List of symbols","Liste des symboles","Symbolverzeichnis"),"symbols");body();number-statements(s("figures"));number-statements(s("tables"));part(L("Additional notes","Notes complémentaires","Zusätzliche Anmerkungen"),"notes")
  declarations();refs();appendix();contact();part(L("Figure legends","Légendes des figures","Abbildungslegenden"),"figure-legends");part(L("Table legends","Légendes des tableaux","Tabellenlegenden"),"table-legends")
  if mode=="complete" and present("supplement"){pagebreak(weak:true);supplement()}
  else if present("supplement"){block(L("Supplementary material is supplied separately.","Le matériel supplémentaire est fourni séparément.","Das Ergänzungsmaterial wird separat bereitgestellt."))}
  if mode!="complete" or not present("supplement"){part(L("Supplementary captions","Légendes supplémentaires","Ergänzende Legenden"),"supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{part(L("Cover letter","Lettre de soumission","Begleitschreiben"),"cover-letter")}else{block(L("The cover letter accompanies the submission separately.","La lettre de soumission est fournie séparément.","Das Begleitschreiben wird separat eingereicht."))}}
}
