#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let fr=meta.lang_code=="fr"
  let L(en,fr-text)=if fr{fr-text}else{en}
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ai-declaration","ethics","data-availability","competing-interests","funding","trial-registration","consent-participate","consent","consent-publication","ethics-methods"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:if fr{"fr"}else{"en"},hyphenate:false,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:L([Table],[Tableau]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:L([Figure],[Graphique]))
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:7.15pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,outlined:false,t)
  let sec(k,l,required:false)={if required or has(s(k)){head(l);s(k)}}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let primary=a.find(x=>x.at("corresponding",default:false))
  if primary==none{primary=a.find(x=>has(x.at("email",default:"")))}
  let title()={set par(first-line-indent:0pt);block(width:100%,text(weight:"bold",size:12pt,meta.title))}
  let identities()=if a.len()>0{
    set par(first-line-indent:0pt)
    for (i,x) in a.enumerate(){
      let degree=""
      block(width:100%,[#x.name#if has(degree){[, #degree]}#if has(marks(x)){super(marks(x))}#if x==primary{super("*")}#if x in equal{super("†")}])
      if has(x.at("present_address",default:"")){block(width:100%,[#L([Present address:],[Adresse actuelle :]) #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
    if equal.len()>1{block(width:100%,[† #equal.map(x=>x.name).join(", ")  #L([contributed equally.],[ont contribué à parts égales.])])}
    for x in a{
      if x==primary{
        block(width:100%,[#if x==primary{L([Correspondence: ],[Correspondance : ])}#x.name#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("phone",default:"")){[, #x.phone]}])
      }
    }
    if has(s("contact-details")){s("contact-details")}
  }
  let article=g("article_type",d:"research")
  let methods-labels=("methods","data and methods","données et méthodologie","méthodes","materials and methods","material and methods","patients and methods")
  let is-methods(n)=n.func()==heading and lower(n.body.at("text",default:"")) in methods-labels
  let nodes=s("body").at("children",default:(s("body"),))
  let has-methods=nodes.any(is-methods)
  let ai-disclosure()=if has(s("ai-declaration")){block(width:100%,[*Declaration of AI-assisted technologies:* #s("ai-declaration")])}
  let na=()
  let statement(label,ks,na-names:(),negative:false,negative-text:[Not applicable.])={
    let vals=ks.map(s).filter(has)
    if has(s("body")) or g("document_part")=="declarations" or vals.len()>0 or negative or na-names.any(x=>x in na){
      head(label)
      if vals.len()>0{vals.join(parbreak())}else if negative{negative-text}else if na-names.any(x=>x in na){[Not applicable.]}
    }
  }
  let method-ethics()=if has(s("ethics-methods")){s("ethics-methods")}else{s("ethics")}
  let declarations()={
    if not meta.is_blind{sec("acknowledgements",L([Acknowledgements],[Remerciements]))}
    if not meta.is_blind{sec("author-contributions",L([Author contributions],[Contributions des auteurs]));sec("credit",[CRediT])}
    else{sec("author-contributions-blind",L([Author contributions],[Contributions des auteurs]));sec("credit-blind",[CRediT])}
    if has(s("funding")) or g("no_funding",d:false){statement(L([Funding],[Financement]),("funding",),negative:g("no_funding",d:false),negative-text:L([No funding was received.],[Aucun financement n’a été reçu.]))}
    if has(s("competing-interests")) or g("no_competing_interests",d:false){statement(L([Conflict of interest],[Conflits d’intérêts]),("competing-interests",),negative:g("no_competing_interests",d:false),negative-text:L([The authors declare no conflicts of interest.],[Les auteurs déclarent n’avoir aucun conflit d’intérêts.]))}
    sec("data-availability",L([Data availability],[Disponibilité des données]))
    sec("ethics",L([Ethics approval],[Approbation éthique]))
    sec("consent-publication",L([Consent for publication],[Consentement à la publication]))
    sec("ai-declaration",L([AI use declaration],[Déclaration d’utilisation de l’IA]))
  }
  let adds()=if has(s("already-known")) or has(s("study-adds")) or has(s("key-points")) or (article in ("research","method") and has(s("body"))){
    block(width:100%,stroke:.6pt,inset:10pt,breakable:true)[
      #block(sticky:true,strong(L([What this paper adds],[Apports du présent article])))
      #parbreak()
      #block(sticky:true,strong(L([What is already known on this subject?],[Ce que l’on sait déjà sur le sujet])))
      #s("already-known")
      #parbreak()
      #block(sticky:true,strong(L([What does this study add?],[Ce que l’étude apporte])))
      #s("study-adds")
      #s("key-points")
    ]
  }
  let title-page()={
    block(width:100%,strong((research:L([Research Article],[Travaux de recherche]),method:L([Methodological Insights],[Coup d’œil méthodologique]),brief:L([Health Brief],[Santé en bref]),profile:L([Statistics Canada Data Resource Profile],[Profil des ressources de données de Statistique Canada])).at(article,default:[Research Article])))
    title();identities()
    if has(g("short_title")){block(width:100%,[#strong(L([Running title:],[Titre courant :])) #g("short_title")])}
    for (k,l) in (("word_count",L([Word count],[Nombre de mots])),("abstract_word_count",L([Abstract word count],[Nombre de mots du résumé])),("table_count",L([Number of tables],[Nombre de tableaux])),("figure_count",L([Number of figures],[Nombre de graphiques]))){if has(g(k)){block(width:100%,[#strong(l): #g(k)])}}
    if not meta.is_blind and has(g("correspondence_fax")){block(width:100%,[#L([Fax:],[Télécopieur :]) #g("correspondence_fax")])}
  }
  let abs-labs=((("abstract-background","abstract-purpose","abstract-objective","abstract-aim"),L([Background],[Contexte])),(("abstract-methods",),L([Data and methods],[Données et méthodologie])),(("abstract-results",),L([Results],[Résultats])),(("abstract-conclusion","abstract-conclusions","abstract-discussion"),L([Interpretation],[Interprétation])))
  let has-abstract()=has(s("abstract")) or abs-labs.any(x=>x.first().any(k=>has(s(k)))) or has(s("trial-registration"))
  let abstracts()={
    if has-abstract(){
      head(L([Abstract],[Résumé]));if has(s("abstract")){s("abstract")}
      for (ks,l) in abs-labs{let v=ks.map(s).filter(has);if v.len()>0{if article=="profile"{v.join(parbreak())}else{block(width:100%)[#strong[#l:] #v.join(parbreak())]}}}
      if has(s("trial-registration")){block(width:100%,s("trial-registration"))}
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong(L([Keywords:],[Mots-clés :])) #meta.keywords_list.join("; ")])}
  }
  let body-text()={
    let done=false
    for n in nodes{
      n
      if not done and is-methods(n){
        if has(method-ethics()){block(width:100%,[#strong(L([Ethics approval and consent:],[Approbation éthique et consentement :])) #method-ethics()])}
        if has(s("consent")){s("consent")}
        done=true
      }
    }
    
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    head(L([References],[Références]));if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:L([Table],[Tableau]),body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    content
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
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
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#if kind==image{L([Figure],[Graphique])}else{L([Table],[Tableau])} #x.n. #if x.title!=none{x.title}]}
      if i>0{pagebreak(weak:true)}
      if (kind==table or (not legends and kind==image)) and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and legends{block(width:100%,above:if legends{15.6pt}else{6pt},caption)}
      if (legends or kind==table) and x.translated!=none{block(above:if legends{15.6pt}else{6pt},x.translated)}
      if (legends or kind==table) and x.note!=none{block(above:if legends{15.6pt}else{6pt},x.note)}
      if not legends{x.footnotes}
    }
  }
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
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:L([Appendix],[Annexe]),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([#L([Appendix],[Annexe]) #letter. #if h.body!=L([Appendix],[Annexe]){h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,L([Appendix],[Annexe]))}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let supplement-index()={
    show selector(text).or(heading,figure,table,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    pdf.artifact(render-appendix())
  }
  let part=g("document_part",d:"main")
  if part=="supplement"{set par.line(numbering:none);title();render-appendix();s("supplementary");sec("supplement-legends",L([Supplementary captions],[Légendes supplémentaires]));refs();return}
  if part in ("figures","tables","legends"){
    set par.line(numbering:none)
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({s("body");s("figures");s("tables")})
    if part=="legends"{block(width:100%,strong([Figure Legends]));s("figure-legends")}
    separate-art(if part=="tables"{table}else{image},legends:part=="legends")
    return
  }
  if part=="title"{title-page();abstracts();return}
  if part=="declarations"{title();identities();declarations();return}
  if part=="cover"{set page(numbering:none);title();if not meta.is_blind{identities();sec("cover-letter",[Cover letter])};return}
  let main-present=has-abstract() or meta.keywords_list.len()>0 or ("body","bibliography","bib_manual","figures","tables","appendix","supplementary","figure-legends").any(k=>has(s(k)))
  title-page()
  if not main-present{return}
  abstracts();if has(s("body")){pagebreak(weak:true)}
  {
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if f.kind==image and part=="complete"{block(width:100%,align(center,{p.body;block([#L([Figure],[Graphique]) #n])}))}else{block(width:100%,[#L([Insert],[Insérer]) #if f.kind==table{L([Table],[Tableau])}else{L([Figure],[Graphique])} #n #L([here],[ici])])}
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:L([Table],[Tableau]),body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);block(width:100%,L([Insert Table here],[Insérer le tableau ici]))}
    body-text();s("figures");s("tables")
  }
  adds();declarations();refs()
  if has(s("appendix")){pagebreak(weak:true);render-appendix()}
  context if has(s("figure-legends")) or query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);head(L([Figure legends],[Légendes des graphiques]));s("figure-legends");separate-art(image,legends:true)}
  if part=="complete"{context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}}
  if part=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);head(L([Supplementary Materials],[Matériel supplémentaire]));s("supplementary")}
    sec("supplement-legends",L([Supplementary captions],[Légendes supplémentaires]))
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);head([Cover letter]);s("cover-letter")}
  }else if ("supplementary","supplement-legends").any(k=>has(s(k))){block(width:100%,L([Supplementary materials are supplied separately.],[Le matériel supplémentaire est fourni séparément.]))}
}
