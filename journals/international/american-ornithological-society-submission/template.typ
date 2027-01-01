#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let front-fields-allowed=g("article_type",d:"Research article") not in ("Book review","Commentary","In Memoriam") or mode=="complete"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:if front-fields-allowed{meta.keywords_list}else{()})
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(left)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set align(left)
  set table(stroke:none,inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote:f=>[(#f.body)]
  set footnote.entry(separator:none)
  show footnote.entry:none
  show figure.where(kind:table):f=>context{
    let start=here()
    counter("aos-note").update(0)
    {
      show footnote:n=>{
        counter("aos-note").step()
        context{
          let mark=numbering("a",counter("aos-note").get().first())
          [#super(mark)#metadata((mark:mark,body:n.body))<aos-note>]
        }
      }
      f
    }
    context for x in query(selector(<aos-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])
    }
  }
  let section(k,title)=if has(s(k)){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){if has(g("article_type")){block(strong(g("article_type")))};block(width:100%,below:15.6pt,sticky:true,strong(meta.title))}
  let people()=if named{
    if has(g("running_title")){[Running title: #g("running_title")];parbreak()}
    if has(g("word_count")){[Word count: #g("word_count")];parbreak()}
    if authors.len()>0{
      block(authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){text("*")}#if a.at("equal_contribution",default:false){[#"#"]}]).join(", "))
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors{
        for (k,label) in (("orcid","ORCID"),("present_address","Present address"),("address","Address"),("note","Author note")){
          if has(a.at(k,default:"")){block([#a.name — #label: #a.at(k)])}
        }
        if not a.at("corresponding",default:false) and has(a.at("email",default:"")){block([#a.name: #a.email])}
      }
      if authors.filter(a=>a.at("equal_contribution",default:false)).len()>1{block([#"#" These authors contributed equally.])}
      s("author-note")
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        block([#text("*") Corresponding author: #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
    }
  }
  let statements()=if named{
    for (k,label) in (("acknowledgements","Acknowledgments"),("funding","Funding statement"),("ethics","Ethics statement"),("competing-interests","Conflict of interest"),("author-contributions","Author contributions"),("data-availability","Data availability")){
      heading(numbering:none,label);if has(s(k)){s(k);parbreak()}
    }
    section("ai-declaration",[Declaration of generative AI in the writing process])
  }
  let front()={
    if not front-fields-allowed{
      if has(s("abstract")) or has(s("foreign-abstract")) or has(g("foreign_title")) or has(g("foreign_keywords")) or meta.keywords_list.len()>0 or has(s("lay-summary")){
        block([This article type omits abstracts, keywords and lay summaries. Any supplied front matter is retained in the complete copy.])
      }
      return
    }
    section("abstract",[Abstract])
    if has(s("foreign-abstract")) or has(g("foreign_title")) or has(g("foreign_keywords")){
      let lang=g("foreign_language",d:"Spanish")
      let (lc,lab,kw)=if lang=="Spanish"{("es",[RESUMEN],[Palabras clave])}else if lang=="French"{("fr",[RÉSUMÉ],[Mots-clés])}else if lang=="Portuguese"{("pt",[RESUMO],[Palavras-chave])}else{("en",[Translated abstract],[Translated keywords])}
      set text(lang:lc)
      if has(g("foreign_title")){block(strong(g("foreign_title")))}
      section("foreign-abstract",lab)
      if has(g("foreign_keywords")){block([#emph(kw): #g("foreign_keywords")])}
    }
    if meta.keywords_list.len()>0{block([#emph([Keywords:]) #meta.keywords_list.sorted(key:lower).join(", ")])}
    section("lay-summary",[Lay summary])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[Literature cited]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let research-body()={
    let body=s("body")
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    if not has(s(key)){body;return}
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let i=nodes.position(x=>x.func()==heading and lower(number-text(x.body)).contains("method"))
    if i==none{body;section(key,[AI use in methods])}
    else{
      let depth=nodes.at(i).at("depth",default:1)
      let b=range(i+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:1)<=depth)
      let end=if b==none{nodes.len()}else{b}
      nodes.slice(0,end).join()
      block(sticky:true,strong([AI use in methods]));s(key);parbreak()
      nodes.slice(end).join()
    }
  }
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let visible-alt(body,cap)={
    let alts=image-alt(body).filter(a=>has(a) and a!=number-text(cap))
    block(width:100%,above:15.6pt,[*Alt text:* #if alts.len()>0{alts.join("; ")}else{[Provide a description of the figure for accessibility.]}])
  }
  show figure.where(kind:image):f=>context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let body=if p==none{f.body}else{p.body}
    let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    pdf.artifact([#metadata((n:n,supp:f.supplement,body:body,cap:cap,note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<aos-art>])
    if mode=="figures"{}else if f.caption==none{f;visible-alt(body,cap)}else{show figure.caption:c=>[#c #visible-alt(body,cap)];f}
  }
  let supplement()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    show figure.where(kind:image):set figure(supplement:[Supplementary Material Figure])
    show figure.where(kind:table):set figure(supplement:[Supplementary Material Table])
    if has(s("appendix")) or has(s("supplementary")){heading(numbering:none)[Supplementary material];s("appendix");parbreak();s("supplementary")}
    section("supporting-information",[Supporting information])
  }
  let content()={front();research-body();s("tables");s("figures")}
  if mode=="title-page"{title();people();statements();return}
  if mode=="cover-letter"{if named{title();people();s("cover-letter")};return}
  if mode=="collaboration-ethics"{if named{title();s("collaboration-ethics")};return}
  if mode=="graphical-abstract"{title();s("graphical-abstract");return}
  if mode=="supplement"{title();supplement();refs();return}
  if mode=="figures"{
    {
      set heading(outlined:false)
      show heading:set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect,table):none
      show figure.where(kind:table):none
      show footnote:none
      pdf.artifact({content();supplement()})
    }
    context for (i,x) in query(<aos-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,x.body);if has(x.cap){block([*#x.supp #x.n.* #x.cap])};visible-alt(x.body,x.cap);x.note;x.footnotes
    }
    return
  }
  title()
  if named{people();statements();pagebreak(weak:true)}
  content();refs()
  let si=("appendix","supplementary","supporting-information").any(k=>has(s(k)))
  if mode=="complete"{
    if si{pagebreak(weak:true);supplement()}
    section("graphical-abstract",[Graphical abstract])
    if named{section("cover-letter",[Cover letter]);section("collaboration-ethics",[Collaboration ethics])}
  }else{
    if si{block(emph([Supplementary material is supplied separately.]))}
    if has(s("graphical-abstract")){block(emph([The graphical abstract is supplied separately.]))}
  }
}
