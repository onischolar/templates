#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(leading:lead,spacing:lead,justify:false)
  let french=meta.lang_code.starts-with("fr")
  let l(en,fr)=if french{fr}else{en}
  let numbered=g("line_numbers",d:true) and part=="main"
  set par.line(numbering:"1",numbering-scope:"document") if numbered
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.where(kind:table):set figure(supplement:l([Table],[Tableau]))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))
  let author-info()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong([#a.name#if a.at("corresponding",default:false){[ (#l([Corresponding author],[Auteur correspondant]))]}]))
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if aff.len()>0{block(width:100%,aff.join("; "))}
      for (lab,k) in (("Email","email"),("Postal address","address"),("Phone","phone"),("ORCID","orcid"),("Professional title","position")){
        if has(a.at(k,default:"")){block([#lab: #a.at(k)])}
      }
    }
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    if corr!=none{block([#l([Corresponding author],[Auteur correspondant]): #corr.name #if has(corr.at("email",default:"")){[; #corr.email]}])}
  }
  let declarations()={
    for (k,t) in (("conflicts",l([Disclosure statement],[Déclaration de conflits d’intérêts])),("ethics",l([Ethics approval],[Approbation éthique])),("consent-participate",l([Consent],[Consentement])),("permissions",l([Permissions],[Autorisations])),("data-availability",l([Data availability statement],[Disponibilité des données])),("ai-declaration",l([AI disclosure],[Utilisation de l’IA])),("trial-registration",l([Trial registration],[Enregistrement de l’essai])),("author-contributions",l([Author contributions],[Contributions des auteurs])),("consent-publication",l([Consent for publication],[Consentement à la publication]))){sec(t,safe(k))}
  }
  let ack()={
    sec(l([Funding],[Financement]),safe("funding"))
    sec(l([Acknowledgments],[Remerciements]),safe("acknowledgements"))
  }
  let author-front()={
    author-info()
    if named{sec(l([Author note],[Note de l’auteur]),"author-note");sec(l([Present address],[Adresse actuelle]),"present-address")}
    else{sec(l([Present address note],[Note sur l’adresse actuelle]),"present-address-blind")}
  }
  let title-file()={
    title()
    author-front()
    
    declarations()
    ack()
  }
  let meaningful-alt(values,title)=values.filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(title).replace(regex("[[:space:]]+")," ")).dedup()
  let alt-text(c)={
    if c==none{return ()}
    if c.func()==image{return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let result=()
    for child in c.at("children",default:()){result+=alt-text(child)}
    if c.has("body"){result+=alt-text(c.body)}
    result
  }
  let alt-line(b,t)={
    let alts=meaningful-alt(alt-text(b),t)
    block(width:100%,[Alt text: #if alts.len()>0{alts.join("; ")}else{[Please add a description of this figure for readers who cannot see it.]}])
  }
  let bib()=if has(s("bibliography")){heading(numbering:none,l([References],[Références]));render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
  let source-art(content,appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((appendix:appendix,kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((appendix:appendix,kind:table,n:none,supplement:l([Table],[Tableau]),body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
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
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.at("appendix",default:false))
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix()={
    if has(s("appendix")){
      let ap=s("appendix")
      let pieces=ap.at("children",default:(ap,))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let a=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        {
          set heading(supplement:l([Appendix],[Annexe]),numbering:(..n)=>if n.pos().len()==1{a}else{a+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([#l([Appendix],[Annexe]) #a. #if h.body!=l([Appendix],[Annexe]){h.body}]))
          if starts.len()==0{heading(level:1,l([Appendix],[Annexe]))}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  let all-art()={source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())}
  let capture(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    if n!=none{block(width:100%,align(center,[#f.supplement #n #l([follows the captions.],[figure après les légendes.])]))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let art-flow(b)={
    show figure.where(kind:image):set figure(alt:"See the separate figure file.")
    show figure.where(kind:image):capture
    show figure.where(kind:table):set figure(alt:"See the separate table file.")
    show figure.where(kind:table):capture
    show table:t=>{block(l([Table follows the captions.],[Le tableau figure après les légendes.]));pdf.artifact([#metadata((kind:table,n:none,supplement:l([Table],[Tableau]),body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])}
    b
  }
  let inline-flow(b)={
    show figure.where(kind:image):f=>context {
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((kind:image,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
      f
    }
    b
  }
  let type-name()={
    let kind=g("article_type",d:"research")
    let names=(research:l([Research article],[Article de recherche]),review:l([Review],[Synthèse]),communication:l([Communication],[Communication]),note:l([Note],[Note]),perspective:l([Perspective],[Perspective]))
    names.at(kind,default:l([Research article],[Article de recherche]))
  }
  let front()={
    title()
    block(type-name())
    author-front()
    for (k,n) in (("primary_subject",l([Primary subject],[Sujet principal])),("secondary_subject",l([Secondary subject],[Sujet secondaire]))){if has(g(k)){block([#n: #g(k)])}}
  }
  let pls()={
    if has(g("plain_title")){heading(numbering:none,g("plain_title"))}else{heading(numbering:none,l([Plain language summary],[Résumé en langage clair]))}
    s("plain-language-summary")
  }
  let supplemental()={
    title()
    block(l([FACETS — Supplementary material],[FACETS — Matériel supplémentaire]))
    author-front()
    s("supplement");bib()
  }
  if part=="title-page"{front();return}
  if part=="supplement"{supplemental();return}
  if part=="cover"{front();sec(l([Cover letter],[Lettre d’accompagnement]),safe("cover-letter"));if named{sec(l([Suggested reviewers],[Évaluateurs proposés]),"reviewer-suggestions");sec(l([Non-preferred reviewers],[Évaluateurs non souhaités]),"reviewer-opposition")};return}
  if part=="response"{title();sec(l([Response to reviewers],[Réponse aux évaluateurs]),"response-to-reviewers");return}
  if part=="plain-summary"{pls();return}
  if part=="graphical-abstract"{title();sec(l([Graphical abstract],[Résumé graphique]),"graphical-abstract");return}
  if part in ("figures","tables"){all-art();separate-art(if part=="tables"{table}else{image});return}
  front()
  if has(s("abstract")) or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    sec(l([Abstract],[Résumé]),"abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#strong(l([Keywords:],[Mots-clés :])) #meta.keywords_list.join("; ")])}
  }
  if has(s("plain-language-summary")) or has(g("plain_title")){
    if part=="preview"{pagebreak(weak:true);pls()}else{block(l([Plain language summary is supplied separately.],[Le résumé en langage clair est fourni séparément.]))}
  }
  if has(s("graphical-abstract")){
    if part=="preview"{sec(l([Graphical abstract],[Résumé graphique]),"graphical-abstract")}else{block(l([Graphical abstract is supplied separately.],[Le résumé graphique est fourni séparément.]))}
  }
  if has(s("body")){pagebreak(weak:true)}
  art-flow({s("body");s("tables");s("figures")})
  sec(l([Notes],[Notes]),"notes")
  declarations();sec(l([Code availability],[Disponibilité du code]),safe("code-availability"));ack()
  if has(s("appendix")){pagebreak(weak:true);art-flow(render-appendix())}
  bib()
  sec(l([Symbols],[Symboles]),"symbols");sec(l([Abbreviations and acronyms],[Abréviations et acronymes]),"abbreviations")
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none,l([Table captions],[Légendes des tableaux]));separate-art(table,legends:true)}
  sec(l([Additional table captions],[Autres légendes des tableaux]),"table-legends")
  context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none,l([Figure captions],[Légendes des figures]));separate-art(image,legends:true)}
  sec(l([Additional figure captions],[Autres légendes des figures]),"figure-legends")
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);set par.line(numbering:none);separate-art(table)}
  context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);set par.line(numbering:none);separate-art(image)}
  if part=="preview"{
    sec(l([Supplementary material],[Matériel supplémentaire]),"supplement")
    sec(l([Cover letter],[Lettre d’accompagnement]),safe("cover-letter"))
    if named{sec(l([Suggested reviewers],[Évaluateurs proposés]),"reviewer-suggestions");sec(l([Non-preferred reviewers],[Évaluateurs non souhaités]),"reviewer-opposition")}
    sec(l([Response to reviewers],[Réponse aux évaluateurs]),"response-to-reviewers")
  }else if has(s("supplement")){block(l([Supporting information is supplied separately.],[Le matériel supplémentaire est fourni séparément.]))}
}
