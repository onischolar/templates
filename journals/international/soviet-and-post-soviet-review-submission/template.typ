#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let ru=meta.lang_code.starts-with("ru")
  let tr(en,r)=if ru{r}else{en}
  let labels=("Bibliography":"Библиография","Acknowledgements":"Благодарности","Funding":"Финансирование","Author contributions":"Вклад авторов","Competing interests":"Конфликт интересов","Ethics":"Этические положения","Data availability":"Доступность данных","AI disclosure":"Раскрытие использования ИИ","Author biography":"Сведения об авторе","Figure captions":"Подписи к рисункам","Additional figure captions":"Дополнительные подписи к рисункам","Table notes":"Примечания к таблицам","Supplementary material":"Дополнительные материалы","Permissions":"Разрешения","Appendix":"Приложение","Figure":"Рисунок","Table":"Таблица","Abbreviations":"Сокращения","Description not supplied.":"Описание не предоставлено.")
  let label(k)=if ru and k in labels{labels.at(k)}else{k}
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","biography")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Brill",)+latin-serif,size:12pt,lang:meta.lang_code,region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(leading:13pt,spacing:13pt,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(above:15.6pt,below:6pt)
  show heading.where(level:3):set block(above:15.6pt,below:6pt)
  show heading.where(level:4):set block(above:15.6pt,below:6pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure(supplement:label("Table"))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:label("Figure"))
  show image.where(alt:none):set image(alt:label("Description not supplied."))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:3pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,label(t));s(k);parbreak()}
  let title()=for t in (meta.title,g("title_en")).filter(has).dedup(){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if (mode=="complete" or g("bibliography_mode",d:"notes-only")=="full") and (present("bibliography") or present("bib_manual")){
      heading(numbering:none,label("Bibliography"))
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}else{s("bib_manual")}
    }else if present("bib_manual"){heading(numbering:none,label("Bibliography"));s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(strong(a.name))
      for u in a.affiliation_list.map(u=>u.name).filter(has).dedup(){block(u)}
      for k in ("department","address","email","phone","fax","orcid","present_address","note"){
        if has(a.at(k,default:"")){block(if k=="present_address"{[#tr("Present address","Текущий адрес"): #a.at(k)]}else{a.at(k)})}
      }
    }
  }
  let abstract()={
    let en=s("abstract-en")
    let original=s("abstract")
    if ru and has(en) and has(original) and original!=en{block(sticky:true,strong[Аннотация]);original;parbreak()}
    let parts=(if not ru or not has(en){original}else{none},en).filter(has).dedup()
    if parts.len()>0{block(sticky:true,strong[Abstract]);{set text(lang:"en");parts.join(parbreak())};parbreak()}
    if meta.keywords_list.len()>0{block([#tr("Keywords","Ключевые слова"): #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){ context {
    let save-h=counter(heading).get()
    let save-i=counter(figure.where(kind:image)).get()
    let save-t=counter(figure.where(kind:table)).get()
    let save-e=counter(math.equation).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:label("Appendix"))
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(label("Appendix"))}
    c;parbreak()
    counter(heading).update(save-h)
    counter(figure.where(kind:image)).update(save-i)
    counter(figure.where(kind:table)).update(save-t)
    counter(math.equation).update(save-e)
  }}
  let art-source(content,main:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<spsr-fig>])
        if main{block(width:100%,[#tr("Insert ill.","Рис.") #n #tr("here.","здесь.")])}
      }
    }
    show image:i=>{pdf.artifact([#metadata((n:none,body:i,title:none,note:none,translated:none,footnotes:[]))<spsr-fig>]);if main{block(tr([Original illustration supplied separately.],[Оригинал иллюстрации предоставляется отдельно.]))}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:table):f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<spsr-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context{if not query(<spsr-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let captured(legends:false)=context{
    for (i,x) in query(<spsr-fig>).map(m=>m.value).enumerate(){
      if legends{
        if x.n!=none or x.title!=none{block(width:100%,[#if x.n!=none{[#label("Figure") #x.n. ]}#if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }else{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.n!=none or x.title!=none{block([#if x.n!=none{[#label("Figure") #x.n. ]}#if x.title!=none{x.title}])}
        if x.note!=none{block(x.note)}
      }
    }
  }
  let body()={abstract();s("body");s("tables");s("figures");appendix()}
  let statements()={
    if named{
      if mode=="complete"{section("Acknowledgements","acknowledgements");section("Author biography","biography")}else{
        if present("acknowledgements"){block(tr([Acknowledgements accompany the separate title page.],[Благодарности входят в отдельный титульный лист.]))}
        if present("biography"){block(tr([Author biographies are supplied separately.],[Сведения об авторах предоставляются отдельно.]))}
      }
      section("Funding","funding");section("Author contributions","author-contributions")
    }
    for (k,l) in (("conflicts","Competing interests"),("ethics","Ethics"),("data-availability","Data availability"),("ai-use","AI disclosure")){section(l,if named{k}else{k+"-blind"})}
    if present("notes"){block([#tr("Additional note","Дополнительное примечание")#footnote(s("notes"))])}
  }
  if mode=="title"{title();identity();abstract();if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author contributions","author-contributions")};return}
  if mode=="biography"{if named{title();identity();section("Author biography","biography")};return}
  if mode=="artwork"{art-source(body());captured();return}
  if mode=="supplement"{heading(numbering:none,label("Supplementary material"));s("supplement");s("supplementary");return}
  title();identity()
  if mode=="complete"{body()}else{art-source(body(),main:true)}
  statements()
  section("Abbreviations","abbreviations")
  refs()
  section("Table notes","table-legends")
  if mode=="complete"{section("Supplementary material","supplement");s("supplementary")}
  else if present("supplement") or present("supplementary"){block(tr([Supplementary material is supplied separately.],[Дополнительные материалы предоставляются отдельно.]))}
  if named{section("Permissions","permissions")}
  if mode!="complete"{context if query(<spsr-fig>).len()>0{heading(numbering:none,label("Figure captions"));captured(legends:true)}}
  section("Additional figure captions","figure-legends")
}
