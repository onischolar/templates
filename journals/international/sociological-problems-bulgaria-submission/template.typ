#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let bg=meta.lang_code=="bg"
  let T(en,bg-text)=if bg{bg-text}else{en}
  let au=meta.authors
  let F=T("Fig.","Фиг.")
  let TB=T("Table","Таблица")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1cm,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show heading:set block(sticky:true,above:13.8pt,below:6pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[#T("Appendix","Приложение") #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  show footnote:it=>{
    context{
      let n=counter(footnote).get().first()
      [#metadata((n:n,body:it.body))<sp-note>#link(label("sp-note-"+str(n)),super(str(n)))]
    }
  }
  set footnote.entry(separator:[])
  show footnote.entry:none
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appendix()=if has(s("appendix")){
    heading(level:1,numbering:none,T("Appendices","Приложения"))
    counter(heading).update(0)
    set heading(numbering:"A.1")
    let app(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:app)
    show figure.where(kind:table):set figure(numbering:app)
    set math.equation(numbering:n=>[(#app(n))])
    show heading.where(level:1,numbering:"A.1"):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let capture(body)={
    show figure:f=>context{
      if f.kind in (image,table){
        let q=oni-parts(f)
        let n=counter(figure.where(kind:f.kind)).at(f.location()).first()
        let nr=if f.numbering==none{none}else{numbering(f.numbering,n)}
        pdf.artifact([#metadata((kind:f.kind,body:if q==none{f.body}else{q.body},title:if q==none{if f.caption==none{none}else{f.caption.body}}else{q.title},translated:if q==none{none}else{q.translated},note:if q==none{none}else{q.note},label:nr))<sp-items>])
        if f.kind==image{block(above:4pt,below:4pt,[#F #nr — #T("see the figure after the text.","вж. фигурата след текста.")])}
        else{block(above:4pt,below:4pt,[#TB #nr — #T("see the table after the text.","вж. таблицата след текста.")])}
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,label:none))<sp-items>#block(above:4pt,below:4pt)[#T("Unnumbered table — see after the text.","Таблица без номер — вж. след текста.")]])
    body
  }
  align(center,text(size:14pt,weight:"bold",meta.title))
  if has(meta.at("title_other",default:"")){align(center,text(size:14pt,weight:"bold",meta.at("title_other",default:"")))}
  if not meta.is_blind and au.len()>0{align(center,au.map(a=>a.name).join(", "))}
  field(T("Abstract","Резюме"),s("abstract"))
  if meta.keywords_list.len()>0{parbreak();[*#T("Keywords","Ключови думи"):* #meta.keywords_list.join(", ")]}
  field(T("Резюме","Abstract"),s("abstract-other"))
  if has(meta.at("keywords_other",default:"")){parbreak();[*#T("Ключови думи","Keywords"):* #meta.at("keywords_other",default:"")]}
  capture({field(T("Introduction","Увод"),s("introduction"));s("body");field(T("Conclusion","Заключение"),s("conclusion"))})
  if not meta.is_blind{field(T("Acknowledgments","Благодарности"),s("acknowledgements")+s("funding"))}
  field(T("Conflict of interest","Конфликт на интереси"),s("conflict-of-interest"))
  capture({appendix();s("tables");s("figures")})
  context{
    let items=query(<sp-items>).map(m=>m.value)
    for a in items{
      pagebreak(weak:true)
      let cap=if a.label==none{none}else{[#if a.kind==image{F}else{TB} #a.label. #if a.title!=none{a.title}]}
      if a.kind==table{
        show figure.where(kind:table):set block(breakable:true)
        figure(a.body,kind:table,caption:cap,numbering:none,supplement:[],outlined:false)
      }else{figure(a.body,kind:image,caption:cap,numbering:none,supplement:[],outlined:false)}
      if a.translated!=none{a.translated}
      if a.note!=none{a.note}
    }
  }
  field(T("Figure legends","Легенди към фигурите"),s("figure-legends"))
  let entries=slots.at("bib_entries",default:())
  let web=entries.filter(e=>e.type in ("webpage","post","post-weblog"))
  let laws=entries.filter(e=>e.type in ("legislation","bill","legal_case","treaty"))
  let ordinary=entries.filter(e=>e.type not in ("webpage","post","post-weblog","legislation","bill","legal_case","treaty"))
  let manual=slots.at("bib_manual",default:none)
  context{
    let notes=query(<sp-note>).map(m=>m.value)
    if notes.len()>0 or has(s("notes")) or web.len()>0{
      heading(level:1,numbering:none,T("Notes","Бележки"))
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      for a in notes{block(width:100%,[#metadata(none)#label("sp-note-"+str(a.n))#super(str(a.n)) #a.body])}
      s("notes")
      if web.len()>0{
        heading(level:2,numbering:none,T("Internet sources","Интернет източници"))
        oni-bib-default(mode:"hanging",entries:web,hanging-indent:1cm,leading:5pt,entry-spacing:5pt)
      }
    }
  }
  if has(manual) or ordinary.len()>0 or laws.len()>0{
    heading(level:1,numbering:none,T("References","Литература"))
    set par(first-line-indent:0pt,leading:5pt)
    if has(manual){manual}
    if ordinary.len()>0{oni-bib-default(mode:"hanging",entries:ordinary,hanging-indent:1cm,leading:5pt,entry-spacing:5pt)}
    if laws.len()>0{
      heading(level:2,numbering:none,T("Legislation and archival sources","Закони и архивни документи"))
      oni-bib-default(mode:"hanging",entries:laws,hanging-indent:1cm,leading:5pt,entry-spacing:5pt)
    }
  }
  if not meta.is_blind and (has(s("author-biography")) or au.len()>0){
    heading(level:1,numbering:none,T("Author biographies","Биографични справки"))
    s("author-biography")
    for a in au{
      parbreak()
      a.name
      if has(a.at("affiliation",default:"")){[, #a.affiliation]}
      if has(a.at("email",default:"")){[, #a.email]}
    }
  }
}
