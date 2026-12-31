#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let fr=meta.lang_code.starts-with("fr")
  let tr(en, french)=if fr{french}else{en}
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"submission")
  let main=mode in ("submission","complete")
  let inline=true
  let lead=3.8pt
  
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:lead,spacing:6pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1.1",..n.pos())}else{none})
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:2):set text(size:10pt,weight:"regular")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tableau]))
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show image.where(alt:none):set image(alt:tr("Description not supplied.","Description non fournie."))
  set table(align:left+top,inset:4pt,stroke:(x:none,y:none))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,{set par(first-line-indent:0pt,justify:false);align(center,strong(meta.title))})}
  let identity()=if named{
    let correspondent=au.find(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    if correspondent==none{correspondent=au.find(a=>has(a.at("email",default:"")))}
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if a==correspondent{text("*")}#if units.len()>0{[: #units.join("; ")]}#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}#if has(a.at("present_address",default:"")){[; #tr([present address:],[adresse actuelle :]) #a.present_address]}#if a==correspondent{[ (#tr([Correspondence],[Correspondance]))]}])
      if named{for (label,k) in ((tr("Department","Département"),"department"),(tr("Location","Lieu"),"location"),(tr("Telephone","Téléphone"),"phone"),(tr("Author note","Note de l’auteur"),"note")){let v=a.at(k,default:"");if has(v){block([#label: #v])}}}
    }
    s("author-details");s("author-note")
    

    
  }
  let abstract()={sec("abstract",tr([Abstract],[Résumé]));if meta.keywords_list.len()>0{block([#strong(tr([Keywords:],[Mots-clés :])) #meta.keywords_list.join(", ")])}}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false, tr([References],[Références]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
      }
    }
  }
  let source(note)=if has(note){note;parbreak()}
  let caption(p)=if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);p.translated}else{p.captions}
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      
      p.words;caption(p);table-body(p.body);source(p.note);p.footnotes
    }
    else{p.body;caption(p);source(p.note);p.footnotes}
  })
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          
          {
            set heading(supplement:tr([Appendix],[Annexe]),numbering:(..n)=>if n.pos().len()==1{letter}else if n.pos().len()<=3{letter+"."+n.pos().slice(1).map(str).join(".")}else{none})
            show heading.where(level:1): h=>block(width:100%,above:lead+12pt,below:lead,sticky:true,strong([#tr([Appendix],[Annexe]) #letter. #if h.body!=tr([Appendix],[Annexe]){h.body}]))

            if starts.len()==0{heading(level:1,tr([Appendix],[Annexe]))}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let capture(content,only:false)={
    show figure.where(kind:image):set figure(alt:tr("Figure supplied separately","Figure fournie séparément"))
    show figure.where(kind:table):set figure(alt:tr("Table supplied separately","Tableau fourni séparément"))
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<export-art>])
      if not only{block(width:100%,align(center,[\[Place #f.supplement #n near here\]]))}
    }
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Fig.],body:i,title:none,note:none,translated:none,footnotes:none))<export-art>#if not only{block(tr([Uncaptioned illustration supplied separately.],[Illustration sans légende fournie séparément.]))}])
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:tr([Table],[Tableau]),body:t,title:none,note:none,translated:none,footnotes:none))<export-art>])
      if not only{pdf.artifact(block([\[Place table near here\]]))}
    }
    if only{
      set math.equation(alt:"Equation")
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(tables-only:false)=context{
    let items=query(<export-art>).map(m=>m.value).filter(x=>(mode!="tables" or x.kind==table) and (mode!="figures" or x.kind==image) and (not tables-only or x.kind==table))
    for (i,x) in items.enumerate(){
      if i>0 or main{pagebreak(weak:true)}
      let cap=if x.title!=none{block(width:100%,below:6pt,sticky:true,[#strong[#if x.kind==table{tr([Table],[Tableau])}else{[Fig.]} #x.n] #x.title])}
      if x.kind==table{cap;table-body(x.body)}else{align(center,x.body);cap}
      source(x.note);x.translated;x.footnotes
    }
  }
  let figure-legends()=context{
    let figs=query(<export-art>).map(m=>m.value).filter(x=>x.kind==image)
    if figs.len()>0{heading(numbering:none,tr([Figure captions],[Légendes des figures]));for x in figs{
      if x.n!=none{block([#strong[#tr([Figure],[Figure]) #x.n:] #x.title])}else if x.title!=none{block(x.title)}
      source(x.note);x.translated;x.footnotes
    }}
    sec("figure-legends",tr([Additional figure captions],[Légendes de figures supplémentaires]))
  }
  let contents()={
    let body=s("body")
    let fields=if named{("ethics","consent","ai-methods")}else{("ethics-blind","consent-blind","ai-methods-blind")}
    let method-info=(fields.last(),)
    let labels=(tr("Research ethics","Éthique de la recherche"),tr("Informed consent","Consentement éclairé"),tr("AI use in methods","Utilisation de l’IA dans les méthodes"))
    if has(body) and method-info.any(k=>has(s(k))){
      let children=body.at("children",default:(body,))
      let i=children.position(x=>x.func()==heading and (lower(number-text(x.body)).contains("method") or lower(number-text(x.body)).contains("méthod")))
      let statements={for (j,k) in fields.enumerate(){if k in method-info and has(s(k)){block(width:100%,[#strong[#labels.at(j):] #s(k)])}}}
      if i==none{body;statements}else{children.slice(0,i+1).join();statements;children.slice(i+1).join()}
    }else{body}
    s("tables");s("figures")
  }
  let statement-headings=(("acknowledgements",tr("Acknowledgments","Remerciements")),("funding",tr("Funding","Financement")),("conflicts",tr("Competing interests","Intérêts concurrents")),("ethics",tr("Ethics approval","Approbation éthique")),("consent",tr("Consent to participate","Consentement à participer")),("consent-publication",tr("Consent for publication","Consentement à la publication")),("author-contributions",tr("Author contributions","Contributions des auteurs")),("data-availability",tr("Data availability","Disponibilité des données")),("ai-disclosure",tr("AI disclosure","Déclaration relative à l’IA")))
  let statement(k)=if named{s(k)}else if k=="acknowledgements"{none}else{s(k+"-blind")}
  let statement-list()={
    if statement-headings.any(((k,t))=>has(statement(k))) or mode=="title"{heading(numbering:none,outlined:false, tr([Statements and Declarations],[Déclarations]))}
    for (i,(k,t)) in statement-headings.enumerate(){
      let val=statement(k)
      if has(val) or k=="conflicts" and mode=="title"{heading(numbering:none,outlined:false,t);if has(val){val;parbreak()}}
    }
  }
  let details()=if has(g("word_count")){block([#tr([Word count:],[Nombre de mots :]) #g("word_count")])}
  if mode=="supplement"{title();block([Archive for History of Exact Sciences]);identity();sec("supplement",tr([Supplementary material],[Matériel supplémentaire]));s("supplementary");sec("supplement-references",tr([Supplementary references],[Références supplémentaires]));return}
  if mode=="title"{title();identity();if named{sec("biography",tr([Author biography],[Biographie de l’auteur]))};details();statement-list();return}
  if mode=="cover"{title();if named{identity();sec("cover-letter",tr([Cover letter],[Lettre de soumission]))}else{sec("cover-letter-blind",tr([Cover letter],[Lettre de soumission]))};return}
  if mode in ("artwork","figures","tables"){set heading(bookmarked:false,outlined:false);set footnote.entry(separator:none);capture({contents();render-appendix()},only:true);replay();return}
  title();identity();abstract();sec("abbreviations",tr([Abbreviations],[Abréviations]))
  if inline{contents();render-appendix()}else{capture(contents());capture(render-appendix())}
  sec("notes",tr([Additional notes],[Notes complémentaires]));if mode=="complete"{statement-list()}else if named and (has(s("biography")) or statement-headings.any(((k,t))=>has(statement(k)))){block(tr([Author declarations and acknowledgments are supplied separately.],[Les déclarations et remerciements des auteurs sont fournis séparément.]))}else if not named{statement-list()}
  sec("archival-sources",tr([Archival sources],[Sources d’archives]));refs()
  sec("figure-legends",tr([Additional figure captions],[Légendes de figures supplémentaires]))
  sec("table-legends",tr([Additional table notes],[Notes de tableaux supplémentaires]))
  if mode=="complete"{sec("supplement",tr([Supplementary material],[Matériel supplémentaire]));s("supplementary");sec("supplement-references",tr([Supplementary references],[Références supplémentaires]));if named{sec("cover-letter",tr([Cover letter],[Lettre de soumission]));sec("biography",tr([Author biography],[Biographie de l’auteur]));details()}else{sec("cover-letter-blind",tr([Cover letter],[Lettre de soumission]))}}
  else{if has(s("supplement")) or has(s("supplementary")) or has(s("supplement-references")){block(tr([Supplementary material is supplied separately.],[Le matériel supplémentaire est fourni séparément.]))};if has(s(if named{"cover-letter"}else{"cover-letter-blind"})){block(tr([The cover letter is supplied separately.],[La lettre de soumission est fournie séparément.]))}}
}
