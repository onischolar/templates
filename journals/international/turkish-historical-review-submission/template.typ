#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in,right:0pt))
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics","consent-participate","ai-declaration","transparency"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let graphics-separate=true
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","cover","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1.5in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let rt=g("short_title")
    if not has(rt){
      let short=""
      for w in str(meta.title).split(" "){
        let candidate=if short==""{w}else{short+" "+w}
        if candidate.len()>50{break}
        short=candidate
      }
      rt=short
    }
    align(right,str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set align(left)
  show heading.where(level:5):set align(left)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let fr=meta.lang_code=="fr"
  let label(en,french)=if fr{french}else{en}
  let translations=("Cover letter":"Lettre de soumission","Prior dissemination":"Diffusion antérieure","Funding":"Financement","Conflicts of interest":"Conflits d’intérêts","Data availability":"Disponibilité des données","Author contributions":"Contributions des auteurs","Acknowledgments":"Remerciements","Ethics statement":"Déclaration éthique","Informed consent":"Consentement éclairé","Supplementary material":"Matériel supplémentaire","Additional figure captions":"Légendes supplémentaires")
  let tr(t)=if fr{translations.at(t,default:t)}else{t}
  let head(t)=heading(numbering:none,t)
  let sect(t,k)=if available(k){head(tr(t));s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",size:10pt,t))
  let wordcounts()={}
  let has-abstract=available("abstract")
  let keywords()=if meta.keywords_list.len()>0{block([#emph(label([Keywords:],[Mots-clés :])) #meta.keywords_list.join(", ")])}
  let abs()=if has-abstract or available("body"){head(label([Abstract],[Résumé]));{set par(first-line-indent:0pt);s("abstract")}}
  let transparency()={
    if available("transparency") or available("data-availability"){
      head([Transparency and Openness Statement]);s("transparency")
      if available("data-availability"){parbreak();s("data-availability")}
    }
  }
  let titlepage()={
    title()
    if named{
      let aff(x)=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let units=authors.map(aff).flatten().dedup()
      block(width:100%,align(center,authors.map(x=>{
        [#x.name#if units.len()>1{super(aff(x).map(u=>numbering("a",units.position(y=>y==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]
      }).join([, ])))
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#if units.len()>1{super(numbering("a",i+1))} #u]))}
      for x in authors{
        let details=(("Postal address",x.at("address",default:"")),("Present address",x.at("present_address",default:"")),("Telephone",x.at("phone",default:"")),("Email",x.at("email",default:"")),("ORCID",x.at("orcid",default:"")))
        if x.at("corresponding",default:false) or details.any(z=>has(z.last())){
          block([#x.name#if x.at("corresponding",default:false){[ (Corresponding author)]}: #details.filter(z=>has(z.last())).map(z=>[#z.first(): #z.last()]).join([; ])])
        }
      }
      abs();keywords()
      if has(g("academic_position")){block([Academic position: #g("academic_position")])}
      if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
      if available("biography"){heading(level:2,numbering:none,label([Biographical note],[Notice biographique]));s("biography")}
      if ("author-note","prior-dissemination","funding","conflicts","data-availability","author-contributions","acknowledgements","ai-declaration").any(available){
        head(label([Author Note],[Note des auteurs]));s("author-note")
        for (label,k) in (("Prior dissemination","prior-dissemination"),("Funding","funding"),("Conflicts of interest","conflicts"),("Data availability","data-availability"),("Author contributions","author-contributions"),("Acknowledgments","acknowledgements")){if available(k){block([#strong(tr(label)): #s(k)])}}
        if available("ai-declaration"){block([#strong(label([Acknowledgments (AI disclosure):],[Remerciements (déclaration IA) :])) #s("ai-declaration")])}
      }
    }
  }
  let refs()=if available("bib_manual") or (mode in ("complete","references") and available("bibliography")){
    pagebreak(weak:true)
    head(if mode in ("complete","references"){label([Reference checking copy],[Bibliographie de vérification])}else{label([Manually entered references],[Références saisies manuellement])})
    if mode in ("complete","references") and available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else if available("bib_manual"){s("bib_manual")}
  }
  let bodyflow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(left,strong([\[Place Table #n here\]])))}
          else{block(width:100%,above:6pt,below:6pt,align(left,strong(if fr{[(Figure #n ici)]}else{[(Figure #n here)]})))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(left,strong([\[Place table here\]])))}
      ])
      if source-only{
        show selector(text).or(raw,line,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
        show quote:q=>q.body
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true,show-body:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if show-body and (break-first or i>0){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:15.6pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:15.6pt,sticky:true,emph(r.title))}
      }
      if show-body{align(center,r.body)}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
      if kind==image and not show-body and has(r.alt){block([#label([Alt text:],[Texte alternatif :]) #r.alt])}
    }
  }
  let appendix(source-only:false)=if available("appendix"){
    if not source-only{pagebreak(weak:true);head(label([Appendix],[Annexe]))}
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0)
    set figure(numbering:n=>[A#n]);if source-only{capture(s("appendix"),source-only:true,tables:false,images:true)}else{capture(s("appendix"),tables:false,images:true)}
  }
  let codeblock()=if available("code"){set text(font:("Courier New",)+mono-stack,size:8pt);show raw:set text(font:("Courier New",)+mono-stack,size:8pt);s("code")}
  if mode=="references"{title();refs();return}
  if mode=="title"{titlepage();if not named{abs();keywords()};return}
  if mode=="cover"{title();if named{sect("Cover letter","cover-letter");sect("Prior dissemination","prior-dissemination")};return}
  if mode=="code"{codeblock();return}
  if mode=="supplement"{title();sect("Supplementary material","supplement");return}

  if mode=="figures" or mode=="legends"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({s("body");s("tables");s("figures")},source-only:true,tables:false,images:true)
    appendix(source-only:true)
    if mode=="legends"{head(label([Figure captions],[Légendes des figures]));s("figure-legends")}
    deferred(image,break-first:false,show-body:mode=="figures");return
  }
  if named{titlepage();if available("body"){pagebreak(weak:true)}}else{title();abs();keywords()}
  if available("body"){if named{title()};capture(bodyflow(s("body")),tables:false,images:true)}
  capture({s("tables");s("figures")},tables:false,images:true)
  sect("Ethics statement","ethics");sect("Informed consent","consent-participate");if not named{sect("Acknowledgments","ai-declaration")}
  appendix();refs()
  sect(label("Data availability","Disponibilité des données"),"data-availability")
  if mode=="complete"{deferred(image);sect("Additional figure captions","figure-legends")}else{
    context if query(<submission-art>).any(m=>m.value.kind==image) or available("figure-legends"){
      pagebreak(weak:true);head(label([Figure captions],[Légendes des figures]));s("figure-legends");deferred(image,break-first:false,show-body:false)
    }
  }
  if mode=="complete"{
    sect("Supplementary material","supplement");if available("code"){pagebreak(weak:true);codeblock()}
    if named{sect("Cover letter","cover-letter")}
  }else{
    if available("supplement"){notice(label([Supplementary material is supplied separately.],[Le matériel supplémentaire est fourni séparément.]))}
    if available("code"){notice(label([Source code is supplied separately.],[Le code source est fourni séparément.]))}
  }
}
