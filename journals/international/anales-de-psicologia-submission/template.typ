#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:1in,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","proposal","revised","complete","title","cover","response")
  let people=if named{meta.authors}else{()}
  let es=meta.lang_code=="es"
  let tr(en,sp)=if es{sp}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:if mode=="cover"{(top:25mm,bottom:25mm,left:30mm,right:22.5mm)}else{(top:25mm,bottom:25mm,x:30mm)},numbering:"1",number-align:top+right)
  set text(font:if mode=="cover"{("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif},size:if mode=="cover"{11pt}else{12pt},lang:meta.lang_code,region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=if mode=="cover"{2.75pt}else{8.7pt}
  let paragraph-gap=lead
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20.7pt,below:20.7pt,sticky:true)
  show heading.where(level:2).or(heading.where(level:3)):set block(above:20.7pt,below:20.7pt,inset:(left:1cm))
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"bold",style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:linebreak())
  show figure.where(kind:image):set figure.caption(separator:linebreak())
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure.caption(position:top)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure.caption:c=>{block(width:100%,sticky:true,[#strong[#c.supplement #c.counter.display(c.numbering)]#linebreak()#emph(c.body)])}
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:1.5pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("artwork","tables","captions")
  show footnote.entry:e=>context{if mode not in ("artwork","tables","captions") and not query(<submission-source-footnote>).any(x=>x.value==e.note.location()) and not query(<export-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,t))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,tr([References],[Referencias]))
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(left,people.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    for code in ("en","es"){
      let body=if code==meta.lang_code{(s("abstract"),s("abstract-"+code)).filter(has).dedup().join([ ])}else{s("abstract-"+code)}
      if has(body){heading(numbering:none,if code=="en"{[Abstract]}else{[Resumen]});body;parbreak()}
      let keys=if code==meta.lang_code{meta.keywords_list}else if code=="en"{meta.keywords_en_list}else{g("keywords_es").split(regex(";\\s*")).filter(has)}
      if keys.len()>0{heading(numbering:none,if code=="en"{[Keywords]}else{[Palabras clave]});block(keys.join(". "))}
    }
  }
  let appendix()=if present("appendix"){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr("Appendix","Anexo"))
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([#tr("Appendix","Anexo") #letter. #h.body]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,tr("Appendix","Anexo"))}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true, inline:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if inline{f}else if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[\[Table #n about here\]])}
          else{block(width:100%,above:6pt,below:6pt,[\[Figure #n about here\]])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>if tables and not inline{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>#if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table appears after the references.]))}])
      }else if inline{t}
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
    if captions-only and rows.len()>0 and mode!="captions"{heading(numbering:none,if kind==image{[Figures]}else{[Tables]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#r.supplement #r.n. #if r.title!=none{r.title}])}
      if captions-only{caption}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{number-text(r.supplement)+" "+if r.n==none{""}else{str(r.n)}})
          show figure.where(kind:image):set figure(supplement:r.supplement)
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)};if r.note!=none{block(r.note)};if r.footnotes!=none{r.footnotes}
    }
  }
  let main-text()={
    s("body");s("figures");s("tables")
  }
  let title-block()={if es{if has(g("translated_title")){title(t:g("translated_title"))};title()}else{title();if has(g("translated_title")){title(t:g("translated_title"))}}}
  let coi()=if named{section("Competing interests","conflicts")}else{section("Competing interests","conflicts-blind")}
  let captions()={deferred(image,captions-only:true);section("Additional figure captions","figure-legends")}
  if mode in ("artwork","captions","tables"){
    title(t:if mode=="tables"{[Tables]}else if mode=="captions"{[Illustration captions]}else{[Illustrations]})
    capture({main-text();appendix()},source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table);section("Table notes","table-legends")}
    else if mode=="captions"{captions();if not meta.is_blind{section("Permissions","permissions")}}
    else{deferred(image,artwork:true)}
  }else if mode=="abstract"{title-block();abstract()}
  else if mode=="title"{title-block();identity();abstract();coi();if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author biography","biography")}}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");s("supplementary")}
  else if mode=="cover"{if named{
    heading(numbering:none)[Authorship letter / Carta de autoría];title-block();identity()
    heading(numbering:none)[Additional information / Información complementaria]
    for (k,label) in (("author-contributions","CRediT contributions"),("conflicts","Conflicts of interest"),("funding","Funding")){heading(numbering:none,label);s(k)}
    for (k,label) in (("acknowledgements","Acknowledgments"),("ai-use","Generative AI use"),("translation-tools","Online translators"),("data-availability","Research data availability"),("suggested-reviewers","Potential expert reviewers"),("cover-letter","Comments to the editor")){section(label,k)}
    section("Author biography","biography")
    heading(numbering:none)[Authorship and license agreement / Declaración de autoría y licencia]
    block([☐ #tr("Agreement to be confirmed by the corresponding author:","Acuerdo que debe confirmar el autor de correspondencia:")])
    for item in (tr("The manuscript is original and has not been previously published.","El manuscrito es original y no se ha publicado previamente."),tr("All co-authors consent to submission of the final version.","Todos los coautores consienten el envío de la versión final."),tr("If accepted, the work is published under CC BY 4.0; authors retain copyright and grant the journal first publication rights.","Si se acepta, se publicará con CC BY 4.0; los autores conservan sus derechos y ceden a la revista el derecho de primera publicación."),tr("The corresponding author assumes responsibility for the manuscript and third-party claims.","El autor de correspondencia asume la responsabilidad del contenido y de las reclamaciones de terceros.")){block([• #item])}
    s("license-agreement")
    if has(g("submission_date")){block([Date: #g("submission_date")])}
    let contact=people.filter(x=>x.at("corresponding",default:false));if contact.len()>0{block([Corresponding author: #contact.first().name])}
  }}
  else if mode=="response"{if named{section("Response to reviewers","reviewer-response")}}
  else{
    title-block();if named{identity()}
    abstract()
    capture(main-text(),tables:true,inline:true)
    if mode=="complete" and named{
      if ("author-contributions","conflicts","funding","acknowledgements","ai-use","translation-tools","data-availability").any(present){heading(numbering:none,tr([Complementary information],[Información complementaria]));for (k,lab) in (("author-contributions","CRediT"),("conflicts","Conflicts of interest"),("funding","Funding"),("acknowledgements","Acknowledgments"),("ai-use","AI use"),("translation-tools","Translation tools"),("data-availability","Data availability")){section(lab,k)}}
    }else{section("Data availability","data-availability-blind");section("AI disclosure","ai-use-blind");if named and ("author-contributions","conflicts","funding","acknowledgements","ai-use","translation-tools","data-availability","suggested-reviewers","license-agreement","biography").any(present){block(emph(tr([Author declarations and details accompany the manuscript in the separate authorship letter.],[Las declaraciones y los datos personales constan en la carta de autoría separada.])))}}
    refs()
    capture(appendix(),tables:true,inline:true)
    context if query(<submission-art>).len()>0{pagebreak(weak:true);heading(numbering:none,tr([List of tables and figures],[Lista de tablas y figuras]));deferred(table,captions-only:true);deferred(image,captions-only:true)}
    section("Table notes","table-legends")
    if mode=="complete" and not meta.is_blind{section("Permissions","permissions")}
    if mode=="complete"{section("Supplementary material","supplement");s("supplementary");if named{section("Cover letter","cover-letter");section("Response to reviewers","reviewer-response");section("Suggested reviewers","suggested-reviewers");section("Authorship agreement","license-agreement");section("Author biography","biography")}}
    else if present("supplement") or present("supplementary"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
    section("Figure captions","figure-legends")
  }
}
