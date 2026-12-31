#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_declaration: meta.at("ai_declaration_blind", default: "")) } else { meta }
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict_of_interest","anonymous_conflict_of_interest"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("conflict-of-interest", "conflict-of-interest-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(v)=v not in (none,"",[],[ ])
  let uk=meta.lang_code=="uk"
  let tr(u,e)=if uk{u}else{e}
  let people=if meta.is_blind{()}else{meta.authors}
  let lead=8.7pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:latin-serif,size:12pt,lang:if uk{"uk"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set par(first-line-indent:(amount:6mm,all:true),leading:lead,spacing:lead,justify:true)
  let line(c)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    c
  })
  if has(p("udc")){line([#tr("УДК","UDC") #p("udc")]);v(7pt)}
  if people.len()>0{
    for a in people{
      let units=a.at("affiliation_list",default:())
      let email=a.at("email",default:"")
      let orcid=a.at("orcid",default:"")
      line({
        strong(a.name)
        if a.name==p("corresponding_author"){[ (#tr("автор для листування","corresponding author"))]}
        for u in units{
          if has(u.name){linebreak();emph(u.name)}
        }
        if has(email){linebreak();emph([e-mail: #link("mailto:"+email,email)])}
        if has(orcid){linebreak();emph([ORCID iD: #orcid])}
      })
      v(4pt)
    }
  }
  block(width:100%,above:18pt,below:18pt,sticky:true,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    text(size:14pt,weight:"bold",upper(meta.title))
  })
  let abstract-body(content,title-label,keys,keyword-label,language)={
    set text(lang:language)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
    if has(content){[#strong(title-label) #content]}
    if has(keys){parbreak();[#emph(keyword-label) #keys]}
  }
  let main-summary=if has(s("abstract")){s("abstract")}else{s(if uk{"abstract-uk"}else{"abstract-en"})}
  if has(main-summary) or meta.keywords_list.len()>0{
    block(width:100%,below:8pt,{
      abstract-body(main-summary,tr([Анотація.],[Abstract.]),"",tr([Ключові слова:],[Keywords:]),if uk{"uk"}else{"en"})
    })
  }
  if has(p("msc")){line([#emph[MSC:] #p("msc")])}
  if meta.keywords_list.len()>0{line([#emph(tr([Ключові слова:],[Keywords:])) #meta.keywords_list.join("; ")])}
  set heading(numbering:if uk{"1.1.1.1.1"}else{none},supplement:tr([Розділ],[Section]))
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13pt,below:12pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  // Actual figures are below-captioned; tables retain the editable native table.
  show figure.where(kind:image):set figure(supplement:tr([Рисунок],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Таблиця],[Table]),numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context block(width:100%,sticky:c.position==top,below:if c.position==top{7pt}else{0pt},above:if c.position==bottom{4pt}else{0pt},align(center,[#strong([#c.supplement #c.counter.display(c.numbering)]). #c.body]))
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(align:left+top)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:tr([Рівняння],[Equation]))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  if uk{
    show heading.where(level:1,numbering:"1.1.1.1.1"): h=>context block([#counter(heading).display("1"). #smallcaps(h.body)])
    s("body")
  }else{
    show heading.where(level:1):set text(weight:"bold")
    show heading.where(level:1): h=>smallcaps(h)
    s("body")
  }
  // The other-language summary is placed before the reference list, as in the current original issues.
  let other-title=if uk{p("title_en")}else{p("title_uk")}
  let other-summary=if uk{s("abstract-en")}else{s("abstract-uk")}
  let other-keys=if uk{meta.keywords_en_list.join("; ")}else{p("keywords_uk")}
  if has(other-title) or has(other-summary) or has(other-keys) or (uk and people.any(oni-a => oni-a.at("name_en", default: "") not in (none, ""))){
    block(width:100%,above:16pt,below:10pt,{
      set text(lang:if uk{"en"}else{"uk"})
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      if (uk and people.any(oni-a => oni-a.at("name_en", default: "") not in (none, ""))) or (not uk and people.len()>0) {
        let translated = if uk {people.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, ""))} else {people.map(a=>a.name)}
        line(emph(translated.join(", ")))
      }
      if has(other-title){block(sticky:has(other-summary),text(size:12pt,weight:"bold",upper(other-title)))}
      abstract-body(other-summary,tr([Abstract.],[Резюме.]),other-keys,tr([Keywords:],[Ключові слова:]),if uk{"en"}else{"uk"})
    })
  }
  if not meta.is_blind and has(s("acknowledgements")){
    heading(numbering:none,tr([Подяки],[Acknowledgments]))
    s("acknowledgements")
  }
  let ai=(p("ai_declaration"),s("ai-declaration")).filter(has)
  let conflict=(p("conflict_of_interest"),s("conflict-of-interest")).filter(has)
  let funding=(p("funding_statement"),s("funding")).filter(has)
  for (label,values,allowed) in ((tr([Декларація щодо використання штучного інтелекту],[AI declaration]),ai,true),(tr([Конфлікт інтересів],[Competing interests]),conflict,true),(tr([Джерела фінансування],[Funding]),funding,not meta.is_blind)){
    if allowed and values.len()>0{
      heading(numbering:none,label)
      for value in values{block(value)}
    }
  }
  if has(s("bibliography")){
    heading(numbering:none,tr([Список літератури],[References]))
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:6mm)
  }
  if has(s("appendix")){
    heading(numbering:none,tr([Додатки],[Appendices]))
    counter(heading).update(0)
    set heading(numbering:if uk{"A.1"}else{none},supplement:tr([Додаток],[Appendix]))
    s("appendix")
  }
  if has(s("abstract")) and has(s(if uk{"abstract-uk"}else{"abstract-en"})) and s("abstract")!=s(if uk{"abstract-uk"}else{"abstract-en"}) {
    block(width:100%,text(style:"italic",if uk{"Заповнено два поля анотації однією мовою. У цьому документі використано основну анотацію; очистіть її, щоб використати іншу."}else{"Two English abstract fields contain text. The main abstract is used; clear it to use the other version."}))
  }
}
