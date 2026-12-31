#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics","consent-participate","ai-declaration","ai-methods","funding","conflicts"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    align(right,str(counter(page).get().first()))
  },footer:none)
  set text(font:if meta.lang_code=="ar"{("Amiri",)+latin-serif}else{("Brill","Amiri")+latin-serif},size:12pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true,inset:0pt)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):set align(if meta.lang_code=="ar"{right}else{left})
  show heading.where(level:2):set align(if meta.lang_code=="ar"{right}else{left})
  
  

  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  show quote.where(block:true):set text(size:11pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let head(t)=heading(numbering:none,t)
  let fr=meta.lang_code=="fr";let ar=meta.lang_code=="ar"
  let tr(t)=if fr{("Acknowledgments":"Remerciements","Funding":"Financement","Ethics statement":"Déclaration éthique","Data availability":"Disponibilité des données","Informed consent":"Consentement éclairé","AI use disclosure":"Déclaration d’utilisation de l’IA","Supplementary material":"Matériel supplémentaire","Author note":"Note des auteurs","Author contributions":"Contributions des auteurs","Competing interests":"Conflits d’intérêts").at(t,default:t)}else if ar{("Acknowledgments":"شكر وتقدير","Funding":"التمويل","Ethics statement":"بيان الأخلاقيات","Data availability":"إتاحة البيانات","Informed consent":"الموافقة المستنيرة","AI use disclosure":"الإفصاح عن استخدام الذكاء الاصطناعي","Supplementary material":"مواد تكميلية","Author note":"ملاحظة المؤلف","Author contributions":"مساهمات المؤلفين","Competing interests":"تضارب المصالح").at(t,default:t)}else{t}
  let sect(t,k)=if available(k){head(tr(t));s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(if ar{right}else{left},text(weight:"regular",meta.title)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",size:10pt,t))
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
      sect("Author note","author-note")
      sect("Author contributions","author-contributions")
      sect("Competing interests","conflicts")
    }
  }

  let abs()={
    let lc=meta.lang_code
    let en=if available("abstract-en"){s("abstract-en")}else if lc=="en"{s("abstract")}else{none}
    let francais=if available("abstract-fr"){s("abstract-fr")}else if lc=="fr"{s("abstract")}else{none}
    head(text(lang:"en",dir:ltr,[Abstract]));set par(first-line-indent:0pt);{set text(lang:"en",dir:ltr);en}
    if lc=="en" and available("abstract-en") and available("abstract"){parbreak();s("abstract")}
    if has(g("keywords_en")) or lc=="en"{block([#emph[Keywords:] #g("keywords_en",d:"") #if lc=="en"{meta.keywords_list.join(", ")}])}
    head(text(lang:"fr",dir:ltr,[Résumé]));{set text(lang:"fr",dir:ltr);francais}
    if lc=="fr" and available("abstract-fr") and available("abstract"){parbreak();s("abstract")}
    if has(g("keywords_fr")) or lc=="fr"{block([#emph[Mots-clés :] #g("keywords_fr",d:"") #if lc=="fr"{meta.keywords_list.join(", ")}])}
    if lc not in ("en","fr"){head(if ar{[ملخص]}else if lc=="de"{[Zusammenfassung]}else if lc=="it"{[Riassunto]}else{[Resumen]});s("abstract");if meta.keywords_list.len()>0{block(meta.keywords_list.join(", "))}}
  }
  let refs()=if available("bibliography") or available("bib_manual") or available("primary-sources") or available("arabic-primary-sources") or available("arabic-studies"){
    pagebreak(weak:true);head(if fr{[Bibliographie]}else if ar{[المراجع]}else{[Bibliography]})
    let keys=g("primary_source_keys",d:"").split(regex("\\s*,\\s*")).filter(has)
    let entries=slots.at("bib_entries",default:())
    let arabic-keys=g("arabic_source_keys",d:"").split(regex("\\s*,\\s*")).filter(has)
    let arabic-entries=entries.filter(e=>e.at("key",default:"") in arabic-keys)
    let other-entries=entries.filter(e=>e.at("key",default:"") not in arabic-keys)
    let group-refs(src,manual-primary,manual-studies,level:2,extra-primary:none,extra-studies:none)={
      let primary=src.filter(e=>e.at("key",default:"") in keys)
      let works=src.filter(e=>e.at("key",default:"") not in keys)
      if primary.len()>0 or has(manual-primary) or has(extra-primary){
        heading(level:level,numbering:none,if fr{[Sources primaires]}else if ar{[المصادر الأولية]}else{[Primary sources]})
        manual-primary;extra-primary;oni-bib-default(mode:"hanging",entries:primary,hanging-indent:.5in,leading:15.6pt,entry-spacing:15.6pt)
      }
      if works.len()>0 or has(manual-studies) or has(extra-studies){
        heading(level:level,numbering:none,if fr{[Études et ouvrages de référence]}else if ar{[الدراسات والمراجع]}else{[Studies and reference works]})
        manual-studies;extra-studies;oni-bib-default(mode:"hanging",entries:works,hanging-indent:.5in,leading:15.6pt,entry-spacing:15.6pt)
      }
    }
    if ar{
      if arabic-entries.len()>0 or available("arabic-primary-sources") or available("arabic-studies"){
        heading(level:2,numbering:none,[المراجع بالحروف العربية])
        group-refs(arabic-entries,s("arabic-primary-sources"),s("arabic-studies"),level:3)
      }
      if other-entries.len()>0 or available("primary-sources") or available("bib_manual"){
        heading(level:2,numbering:none,[المراجع بالحروف اللاتينية])
        group-refs(other-entries,s("primary-sources"),s("bib_manual"),level:3)
      }
    }else{group-refs(entries,s("primary-sources"),s("bib_manual"),extra-primary:s("arabic-primary-sources"),extra-studies:s("arabic-studies"))}
  }
  let declarations()={
    sect("Ethics statement","ethics");sect("Informed consent","consent-participate")
    sect("Data availability","data-availability")
  }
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(left,{f.supplement;[ ];n;[. ];if p!=none{p.title}else if f.caption!=none{f.caption.body};linebreak();[\[Place table here\]]}))}
          else{block(width:100%,above:6pt,below:6pt,align(left,{f.supplement;[ ];n;[. ];if p!=none{p.title}else if f.caption!=none{f.caption.body};linebreak();[(Place figure here)]}))}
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
  let source-art(content)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<submission-art>])
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
    content
  }
  show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and not query(<article-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let start=here()
    counter("article-table-note").update(0)
    {
      show footnote:f=>{
        counter("article-table-note").step()
        context{
          let mark=numbering("a",counter("article-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<article-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<article-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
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
      if show-body{if kind==table{table-body(r.body)}else{align(center,r.body)}}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
      if kind==image and not show-body and has(r.alt){block([Alt text: #r.alt])}
    }
  }

  let appendix(source-only:false)=if available("appendix"){
    if not source-only{pagebreak(weak:true);head([Appendix])}
    // Continuous Arabic figure/table numbers; appendix follows references.
    if source-only{capture(s("appendix"),source-only:true,tables:true,images:true)}else{capture(s("appendix"),tables:true,images:true)}
  }
  let ack()=if named{sect("Acknowledgments","acknowledgements");sect("Funding","funding");sect("AI use disclosure","ai-declaration")}
  if mode=="title"{titlepage();abs();ack();return}
  if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Source code","code");return}
  if mode in ("figures","legends"){
    set footnote.entry(separator:none);source-art({s("body");s("tables");s("figures");s("appendix")})
    if mode=="legends"{head(if fr{[Légendes et textes alternatifs]}else if ar{[التعليقات والنصوص البديلة]}else{[Figure captions and alt text]});s("figure-legends");deferred(image,break-first:false,show-body:false);sect("Image credits","image-credits")}
    else{deferred(image,break-first:false)}
    return
  }
  if named{titlepage();abs();ack();if available("body"){pagebreak(weak:true);title()}}else{title();abs()}
  if mode=="complete"{s("body");s("tables");s("figures")}else{capture({s("body");s("tables");s("figures")},tables:false,images:true)}
  sect("AI use in research methods","ai-methods");declarations()
  if meta.is_blind{sect("AI use disclosure","ai-declaration")}
  if available("appendix"){
    head(if fr{[Annexe]}else if ar{[ملحق]}else{[Appendix]})
    if mode=="complete"{s("appendix")}else{capture(s("appendix"),tables:false,images:true)}
  }
  refs();sect("Additional figure captions","figure-legends");sect("Image credits","image-credits")
  if mode=="complete"{sect("Supplementary material","supplement");sect("Source code","code")}
}
