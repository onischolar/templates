#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let language=meta.lang_code
  let tr(az,ru,en)=if language=="ru"{ru}else if language=="en"{en}else{az}
  let capital(body)={
    if language!="az"{upper(body)}
    else if body.func()==text{upper(body.text.replace("i","İ"))}
    else if body.has("children"){body.children.map(capital).join()}
    else{upper(body)}
  }
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let table-name=tr([Cədvəl],[Таблица],[Table])
  let figure-name=tr([Şəkil],[Рисунок],[Figure])
  let graph-name=tr([Qrafik],[График],[Graph])
  let paragraph-no()=calc.max(1,counter(heading).get().at(1,default:1))
  let chapter-no()=calc.max(1,counter("wcu-chapter").get().first())
  let fnum(n)=[#chapter-no().#paragraph-no().#n]
  show: oni-academic-defaults.with(continued:(page,last)=>if page==0{none}else{
    context{
      if query(figure.where(kind:table)).len()>1{
        let number=fnum(counter(figure.where(kind:table)).get().first())
        tr([Cədvəl #number#[-ün ardı]],[Продолжение таблицы #number],[Continuation of Table #number])
      }else{tr([ardı],[продолжение],[continued])}
    }
  })
  show: oni-figures.with(layout:q=>{
    if q.above{
      q.captions
      q.words
      q.body
    }else{
      q.body
      q.captions
    }
    if q.note!=none{
      block(width:100%,above:4pt,{
        set text(size:12pt)
        set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
        align(left,q.note)
      })
    }
    q.footnotes
  })
  set document(title:meta.title,author:if has(author){(author,)}else{()},keywords:meta.keywords_list)
  let lead=7pt
  set text(font:latin-serif,size:14pt,lang:language,region:tr("AZ","RU","US"),fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.5mm,all:true),leading:lead,spacing:lead,justify:true)
  set page(paper:"a4",margin:(left:30mm,right:10mm,top:20mm,bottom:20mm),numbering:none,header:none,footer:none)
  let c(body)=block(width:100%,align(center,body))
  let next()=pagebreak(weak:true)
  if p("document_type",default:"thesis")=="summary"{
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    c(strong(capital([#meta.title])))
    v(20pt)
    c(strong(tr([Xülasə],[Резюме],[Summary])))
    v(18pt)
    let sections=(
      ("summary-relevance",tr([Tədqiqatın aktuallığı:],[Актуальность исследования:],[Relevance of the research:])),
      ("summary-aim",tr([Tədqiqatın məqsədi:],[Цель исследования:],[Purpose of the research:])),
      ("summary-methods",tr([İstifadə olunmuş tədqiqat metodları:],[Методы исследования:],[Research methods:])),
      ("summary-data",tr([Tədqiqatın informasiya bazası:],[Информационная база исследования:],[Research information base:])),
      ("summary-limits",tr([Tədqiqatın məhdudiyyətləri:],[Ограничения исследования:],[Research limitations:])),
      ("summary-novelty",tr([Tədqiqatın elmi yeniliyi və praktiki nəticələri:],[Научная новизна и практические результаты:],[Scientific novelty and practical results:])),
      ("summary-use",tr([Nəticələrin istifadə oluna biləcəyi sahələr:],[Области применения результатов:],[Fields of application of the results:]))
    )
    let any-sections=sections.any(a=>has(s(a.first())))
    if any-sections{
      for (k,label) in sections{
        if has(s(k)){
          block(sticky:true,strong(label))
          s(k)
          v(6pt)
        }
      }
      if has(s("abstract")) {
        block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,
          tr([Ümumi xülasə ayrıca göstərilmir. Mətni müvafiq strukturlaşdırılmış xülasə bölmələrinə köçürün.],[Общее резюме не выводится отдельно. Перенесите текст в соответствующие разделы структурированного резюме.],[The general abstract is not included alongside the structured summary. Move its text into the corresponding summary sections.]))
      }
    }else if has(s("abstract")){s("abstract")}else{s("body")}
    if meta.keywords_list.len()>0{v(12pt);[ #emph(tr([Açar sözlər:],[Ключевые слова:],[Keywords:])) #meta.keywords_list.join(", ")]}
    if named and has(author){
      block(breakable:false,above:12pt,grid(columns:(1fr,auto),align:(left,right),author,line(length:35mm,stroke:.5pt)))
    }
  }else{
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,tr([Açar sözlər ayrıca xülasə sənədində göstərilir. Çıxış növü üçün Xülasə seçin.],[Ключевые слова приводятся в отдельной аннотации. Выберите «Резюме» в параметрах вывода.],[Keywords appear in the separately submitted summary. Select Summary in the output settings.]))}
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      c(strong(tr(
        [AZƏRBAYCAN RESPUBLİKASI ELM VƏ TƏHSİL NAZİRLİYİ],
        [МИНИСТЕРСТВО НАУКИ И ОБРАЗОВАНИЯ АЗЕРБАЙДЖАНСКОЙ РЕСПУБЛИКИ],
        [MINISTRY OF SCIENCE AND EDUCATION OF THE REPUBLIC OF AZERBAIJAN]
      )))
      c(strong(tr([QƏRBİ KASPİ UNİVERSİTETİ],[ЗАПАДНО-КАСПИЙСКИЙ УНИВЕРСИТЕТ],[WESTERN CASPIAN UNIVERSITY])))
      v(14pt)
      align(right,emph(tr([Əlyazması hüququnda],[На правах рукописи],[As a manuscript])))
      v(1fr)
      c(strong(meta.title))
      v(18pt)
      c(strong(tr([MAGİSTR DİSSERTASİYASI],[МАГИСТЕРСКАЯ ДИССЕРТАЦИЯ],[MASTER’S DISSERTATION])))
      v(.8fr)
      grid(columns:(auto,1fr),column-gutter:8pt,row-gutter:12pt,align:(left+top,left+top),
        strong(tr([İxtisasın şifri və adı:],[Шифр и название специальности:],[Specialty code and name:])),p("program"),
        strong(tr([İxtisaslaşma:],[Специализация:],[Specialisation:])),p("specialisation"),
        strong(tr([Qrup:],[Группа:],[Group:])),if named{p("group")}else{[]})
      v(18pt)
      let lines=(
        (tr([Magistrant],[Магистрант],[Master’s student]),author,false),
        (tr([Elmi rəhbər:],[Научный руководитель:],[Academic supervisor:]),p("supervisor"),true),
        (tr([Magistratura şöbəsinin müdiri:],[Заведующий отделом магистратуры:],[Head of the Master’s Department:]),p("graduate_head"),true),
        (tr([Kafedra müdiri:],[Заведующий кафедрой:],[Head of Department:]),p("department_head"),true)
      )
      if named{
        for (label,value,sign) in lines{
          if has(value){
            grid(columns:(1fr,1.3fr,24mm),column-gutter:6pt,align:(left+top,left+top,right+top),
              strong(label),value,if sign{line(length:20mm,stroke:.45pt)}else{[]})
            v(12pt)
          }
        }
      }
      v(1fr)
      c(strong([#tr([Bakı],[Баку],[Baku])#if has(p("year")){[ – #p("year")]}]))
    }
    next()
    set page(numbering:"1",number-align:bottom+right,footer:context align(right,text(size:12pt,counter(page).display("1"))))
    if named and has(author) and p("include_oath",default:"yes")=="yes"{
      v(30pt)
      c(strong(tr([Elm andı],[Научная клятва],[Academic oath])))
      v(30pt)
      if has(s("declaration")){s("declaration")}else{
        tr(
          [Mən, #author, and içirəm ki, “#meta.title” mövzusunda magistr dissertasiyasını elmi əxlaq normalarına və istinad qaydalarına tam riayət etməklə və istifadə etdiyim bütün mənbələri ədəbiyyat siyahısında əks etdirməklə yazmışam.],
          [Я, #author, подтверждаю, что подготовил(а) магистерскую диссертацию «#meta.title» с соблюдением норм научной этики и правил цитирования, а все использованные источники включены в список литературы.],
          [I, #author, affirm that I prepared the master’s dissertation “#meta.title” in accordance with academic ethics and citation requirements, and have listed all sources used.]
        )
      }
      next()
    }
    let intro(t)=t in ([Giriş],[GİRİŞ],[Introduction],[INTRODUCTION],[Введение],[ВВЕДЕНИЕ])
    let conclusion(t)=t in ([Nəticə],[NƏTİCƏ],[Nəticə və təkliflər],[NƏTİCƏ VƏ TƏKLİFLƏR],[Conclusion],[CONCLUSION],[Conclusions],[CONCLUSIONS],[Заключение],[ЗАКЛЮЧЕНИЕ])
    let chapter-label(n,dot:true)=[#tr([#numbering("I",n) Fəsil],[Глава #numbering("I",n)],[Chapter #numbering("I",n)])#if dot{[.]}]
    let hn(..ns)={
      let n=ns.pos()
      if n.len()==1{chapter-label(calc.max(1,counter("wcu-chapter").get().first()+1))}
      else{numbering("1.1.",counter("wcu-chapter").get().first(),..n.slice(1))}
    }
    let appnum(..ns)=if ns.pos().len()==1{[#tr([Əlavə],[Приложение],[Appendix]) #str(ns.pos().first())]}else{numbering("1.1",..ns.pos())}
    set heading(numbering:hn)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(sticky:true,above:14pt,below:14pt)
    show heading:set align(center)
    let section(title,body,listed:true,owned-heading:false)={
      next()
    let slot-nodes=if body.has("children"){body.children}else{(body,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,title)
      body
    }
  }
    show ref:it=>{
      let h=it.element
      if h!=none and h.func()==heading and h.level==1{
        if h.numbering==hn{
          if intro(h.body) or conclusion(h.body){link(it.target,h.body)}
          else{link(it.target,chapter-label(counter("wcu-chapter").at(h.location()).first()+1,dot:false))}
        }else if h.numbering==appnum{
          link(it.target,[#tr([Əlavə],[Приложение],[Appendix]) #counter(heading).at(h.location()).first()])
        }else if h.numbering==none{link(it.target,h.body)}else{it}
      }else if h!=none and h.func()==figure and query(figure.where(kind:h.kind)).len()==1{
        link(it.target,h.supplement)
      }else if h!=none and h.func()==math.equation and query(math.equation.where(block:true)).len()==1{
        link(it.target,tr([Düstur],[Формула],[Equation]))
      }else{it}
    }
    context if query(heading.where(outlined:true)).len()>0{
      heading(numbering:none,outlined:false,tr([MÜNDƏRİCAT],[СОДЕРЖАНИЕ],[TABLE OF CONTENTS]))
      {
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        show outline.entry:e=>{
          let h=e.element
          if h.func()==heading and h.level==1{
            let top=if h.numbering==hn and not intro(h.body) and not conclusion(h.body){[#chapter-label(counter("wcu-chapter").at(h.location()).first()+1) #capital(h.body)]}
            else if h.numbering==appnum{[#e.prefix() #e.body()]}else{capital(e.body())}
            link(h.location(),e.indented([],[#strong(top) #box(width:1fr,e.fill) #e.page()]))
          }else if h.numbering==hn and counter("wcu-chapter").at(h.location()).first()==0{
            []
          }else{link(h.location(),e.indented(e.prefix(),[#e.body() #box(width:1fr,e.fill) #e.page()]))}
        }
        outline(title:none,target:heading.where(outlined:true),depth:4,indent:12pt)
      }
      next()
    }
    show figure.where(kind:image):set figure(supplement:figure-name,numbering:fnum)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure(supplement:table-name,numbering:fnum)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:"graph"):set figure(supplement:graph-name,numbering:fnum)
    show figure.caption:cap=>context block(width:100%,sticky:cap.position==top,below:if cap.position==top{4pt}else{0pt},{
      set text(size:14pt,weight:"bold")
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let kind=if cap.supplement==table-name{table}else if cap.supplement==graph-name{"graph"}else{image}
      let numbered=query(figure.where(kind:kind)).len()>1
      let title=[#cap.supplement#if numbered and cap.numbering!=none{[ ];cap.counter.display(cap.numbering)}. #cap.body]
      align(if cap.position==top{right}else{center},title)
    })
    show figure:set block(above:lead,below:lead)
    set table(align:left+top)
    show table:set text(size:12pt)
    show table.cell:set par(first-line-indent:0pt,leading:0pt,justify:false)
    show table.cell:set align(left+top)
    set math.equation(numbering:n=>if query(math.equation.where(block:true)).len()>1{[(#fnum(n))]}else{[]},supplement:tr([Düstur],[Формула],[Equation]))
    show math.equation:set block(above:21pt,below:21pt)
    show quote.where(block:true):set text(size:12pt,style:"italic")
    show quote.where(block:true):set par(first-line-indent:0pt,leading:6pt)
    show quote.where(block:true):set block(inset:(left:10mm,right:10mm))
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:0pt)
    let reset()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:"graph")).update(0)
      counter(math.equation).update(0)
    }
    counter(heading).update(0)
    if has(s("introduction")){section(tr([GİRİŞ],[ВВЕДЕНИЕ],[INTRODUCTION]),s("introduction"),owned-heading:true)}
    {
      show heading.where(level:1,numbering:hn):h=>context{
        next()
        if intro(h.body) or conclusion(h.body){
          block(width:100%,sticky:true,above:0pt,below:14pt,align(center,capital(h.body)))
        }else{
          counter("wcu-chapter").step()
          reset()
          block(width:100%,sticky:true,above:0pt,below:49pt,align(center,[
            #set text(hyphenate:false)
            #context chapter-label(counter("wcu-chapter").get().first()) #capital(h.body)
          ]))
        }
      }
      show heading.where(level:2,numbering:hn):h=>context{
        reset()
        block(width:100%,sticky:true,above:28pt,below:28pt,{
          set par(first-line-indent:0pt,justify:false)
          align(left,[#if counter("wcu-chapter").get().first()>0{counter(heading).display(h.numbering);[ ]}#h.body])
        })
      }
      show heading.where(level:3,numbering:hn):h=>context if counter("wcu-chapter").get().first()==0{
        block(width:100%,sticky:true,above:28pt,below:28pt,align(left,h.body))
      }else{h}
      show heading.where(level:4,numbering:hn):h=>context if counter("wcu-chapter").get().first()==0{
        block(width:100%,sticky:true,above:28pt,below:28pt,align(left,h.body))
      }else{h}
      show heading.where(level:3):set align(left)
      show heading.where(level:3):set block(above:28pt,below:28pt)
      show heading.where(level:4):set align(left)
      s("body")
    }
    if has(s("conclusion")){section(tr([NƏTİCƏ],[ЗАКЛЮЧЕНИЕ],[CONCLUSION]),s("conclusion"))}
    if has(s("bibliography")) or has(s("bib_manual")){
      section(tr([İSTİFADƏ EDİLMİŞ ƏDƏBİYYAT SİYAHISI],[СПИСОК ИСПОЛЬЗОВАННОЙ ЛИТЕРАТУРЫ],[LIST OF REFERENCES]),{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        render-bib(s("bibliography"),hanging-indent:0pt)
      })
    }
    if has(s("appendix")){
      section(tr([ƏLAVƏLƏR],[ПРИЛОЖЕНИЯ],[APPENDICES]),{
        set text(size:12pt)
        set par(leading:0pt,spacing:0pt)
        counter(heading).update(0)
        {
          set heading(numbering:appnum,supplement:tr([Əlavə],[Приложение],[Appendix]))
          let an(n)=[#numbering("A",counter(heading).get().first()).#n]
          show figure.where(kind:image):set figure(numbering:an)
          show figure.where(kind:table):set figure(numbering:an)
          set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
          show heading.where(level:1,numbering:appnum):h=>{reset();h}
          s("appendix")
        }
      })
    }
    if has(s("abbreviations")){section(tr([İXTİSARLAR VƏ ŞƏRTİ İŞARƏLƏR],[СПИСОК СОКРАЩЕНИЙ И УСЛОВНЫХ ОБОЗНАЧЕНИЙ],[ABBREVIATIONS AND SYMBOLS]),s("abbreviations"))}
  }

  if (p("document_type",default:"thesis")!="summary") and ("abstract", "summary-relevance", "summary-aim", "summary-methods", "summary-data", "summary-limits", "summary-novelty", "summary-use",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(tr([Xülasə ayrıca ixrac olunur. Sənəd növündə “Xülasə” seçin.],[Резюме экспортируется отдельно. Выберите «Резюме» в типе документа.],[The summary is exported separately. Select Summary in Document type.])))
  }
}
