#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let doc=m("degree")=="doctor"
  let ch=m("heading_style")=="chinese"
  let degree=if doc{"博士"}else{"碩士"}
  let candidate=if meta.is_blind {""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind {""}else{m(k)}
  let title=m("title")
  let face=zh-serif
  let lead=if m("lang").starts-with("en") and m("line_height")=="2"{12pt}else{6pt}
  let sheet=(paper:"a4",margin:(top:4cm,bottom:3cm,x:3cm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let chapters=chunks.any(x=>x.func()==heading)
  let work=body not in (none,[],[ ])
  let financial(n)={
    let t=numbering("一",n)
    for (a,b) in (("一","壹"),("二","貳"),("三","參"),("四","肆"),("五","伍"),("六","陸"),("七","柒"),("八","捌"),("九","玖"),("十","拾"),("百","佰"),("千","仟")){t=t.replace(a,b)}
    t
  }
  let centered(c,size:14pt,face:face,weight:"regular",leading:5pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:leading,spacing:0pt,justify:false)
    align(center,text(font:face,size:size,weight:weight,c))
  })
  let signature(n)=block(width:100%,{
    text(size:12pt,n)
    v(15pt)
    line(length:100%,stroke:.5pt)
  })
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:lead,spacing:6pt)
  page(..sheet,numbering:none,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt)
    centered([國立高雄科技大學],size:26pt)
    v(5mm)
    centered(m("department"),size:26pt,leading:10pt)
    v(5mm)
    centered(degree+"論文",size:24pt)
    v(3cm)
    centered(title,size:20pt,leading:8pt)
    if m("title_en")!=""{v(5mm);centered(m("title_en"),size:20pt,face:latin-serif,leading:8pt)}
    v(1fr)
    centered([研究生：#candidate],size:18pt)
    v(1cm)
    centered([指導教授：#private("supervisor")],size:18pt)
    v(3cm)
    centered([中華民國 #m("date")],size:20pt)
  })
  if candidate!="" or chapters or has("abstract") or has("abstract-en"){
    page(..sheet,numbering:none,header:none,footer:none,{
      set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
      centered(title,size:18pt,leading:7pt)
      if m("title_en")!=""{v(12pt);centered(m("title_en"),size:14pt,face:latin-serif,leading:5pt)}
      v(20pt)
      align(center,grid(columns:(auto,1fr,auto,1fr),column-gutter:4pt,row-gutter:6pt,align:left+top,
        [研究生：],candidate,[Student:],private("author_en"),
        [指導教授：],private("supervisor"),[Advisor:],private("supervisor_en"),
      ))
      v(22pt)
      centered([國立高雄科技大學],size:16pt)
      centered(m("department"),size:14pt)
      centered(degree+"論文",size:14pt)
      v(12pt)
      {
        set text(font:latin-serif,size:12pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
        align(center,{
          if doc{[A Dissertation]}else{[A Thesis]}
          linebreak()
          [Presented to]
          linebreak()
          m("department_en")
          linebreak()
          [National Kaohsiung University of Science and Technology]
          linebreak()
          [in Partial Fulfillment of the Requirements]
          linebreak()
          [for the Degree of]
          linebreak()
          if m("degree_en")!=""{m("degree_en")}else{if doc{[Doctor]}else{[Master]}}
          if m("major_en")!=""{linebreak();[in];linebreak();m("major_en")}
          v(16pt)
          m("date_en")
          linebreak()
          [Kaohsiung, Taiwan, Republic of China]
        })
      }
      v(1fr)
      centered([中華民國 #m("date")],size:14pt)
    })
  }
  if not meta.is_blind and has("recommendation"){
    page(..sheet,numbering:none,header:none,footer:none,{
      centered([國立高雄科技大學],size:18pt)
      centered([研究所#degree 班],size:16pt)
      centered([論文指導教授推薦書],size:18pt)
      v(30pt)
      s("recommendation")
      v(30pt)
      grid(columns:(auto,1fr),column-gutter:10pt,align:left+bottom,[指導教授],signature(private("supervisor")))
    })
  }
  if not meta.is_blind and (candidate!="" or has("approval")){
    page(..sheet,numbering:none,header:none,footer:none,{
      if has("approval"){s("approval")}else{
        set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
        centered([國立高雄科技大學#if m("campus")!=""{[（#m("campus") 校區）]} 研究所學位論文考試審定書],size:16pt)
        v(16pt)
        centered([#m("department") #degree 班],size:14pt)
        v(8pt)
        centered([研究生 #candidate 所提之論文],size:14pt)
        v(12pt)
        [論文名稱（中文）：#title]
        v(12pt)
        [論文名稱（英／日／德文）：#m("title_en")]
        v(14pt)
        centered([經本委員會審查，符合#degree 學位論文標準。],size:14pt)
        v(12pt)
        [學位考試委員會]
        let members=private("committee").replace("；",";").split(";").filter(x=>x!="")
        grid(columns:(auto,1fr,1fr),column-gutter:12pt,row-gutter:10pt,align:left+bottom,
          [召集人],signature(members.first(default:"")),[簽章],
          [委員],signature(members.at(1,default:"")),signature(members.at(2,default:"")),
          ..range(3,calc.max(7,members.len()+if calc.even(members.len()){1}else{0}),step:2).map(i=>([],signature(members.at(i,default:"")),signature(members.at(i+1,default:"")))).flatten(),
          [指導教授],signature(private("supervisor")),[簽章],
          [系所主管],signature(private("director")),[簽章],
        )
        v(12pt)
        centered([中華民國 #m("defense_date")],size:12pt)
        align(right,text(size:10pt,[保存期限：永久]))
      }
    })
  }
  if not meta.is_blind and (candidate!="" or has("copyright")){
    page(..sheet,numbering:none,header:none,footer:none,{
      if has("copyright"){s("copyright")}else{
        set par(first-line-indent:0pt,leading:3pt,spacing:5pt)
        centered([國立高雄科技大學學位論文著作權歸屬協議書],size:16pt,weight:"bold")
        v(8pt)
        [論文名稱：#title　論文種類：#degree 論文]
        parbreak()
        [研究生：#candidate　系所名稱：#m("department")]
        parbreak()
        [指導教授：#private("supervisor")]
        parbreak()
        [共同指導教授：#private("co_supervisor")]
        line(length:100%,stroke:.5pt)
        [茲為保障著作人著作權益，並就論文著作權之歸屬及事後權利行使方式，包括論文應如何公開發表、發表時應如何標示著作人姓名、論文事後可作何種修改以及未來應如何授權他人利用等事項，碩、博士生與指導（含共同指導）教授依下列原則達成協議：]
        parbreak()
        [一、碩、博士生所撰寫之論文，如指導（或共同指導）教授僅為觀念之指導，並未參與內容表達之撰寫，依著作權法規定，學生為該論文之著作人，並於論文完成時，即享有該論文之著作權，指導教授無法於事後主張為共同著作人，亦不得共同掛名為著作人。（著作權法第10條之1）]
        parbreak()
        [二、如指導（或共同指導）教授不僅為觀念之指導，且參與內容之表達而與學生共同完成論文，且各人之創作，不能分離利用者，則為共同著作，學生與指導教授為論文的共同著作人並共同享有著作權，此等共同著作著作權（包括著作財產權及著作人格權）的行使，即應取得碩、博士生與指導（或共同指導）教授之共同同意後，始得為之。（著作權法第8條、著作權法第40條之1第1項）]
        parbreak()
        [三、依上述原則，本論文之著作權歸屬：]
        let check(k)=box(width:11pt,height:11pt,stroke:.5pt,baseline:2pt,align(center+horizon,if m("rights")==k{[✓]}else{[]}))
        [#check("student") 研究生單獨擁有。]
        parbreak()
        [#check("joint") 研究生與指導教授共同擁有。]
        parbreak()
        [#check("coadvisor") 研究生、指導教授及共同指導教授共同擁有。]
        v(10pt)
        grid(columns:(auto,1fr,auto),column-gutter:8pt,row-gutter:8pt,align:left+bottom,
          [研究生],signature(candidate),[日期：　年　月　日],
          [指導教授],signature(private("supervisor")),[日期：　年　月　日],
          [共同指導教授],signature(private("co_supervisor")),[日期：　年　月　日],
        )
      }
    })
  }
  let fronthead(t,listed:true)={
    show heading:it=>centered(it.body,size:18pt,weight:"bold")
    heading(t,numbering:none,outlined:listed)
    v(12pt)
  }
  if has("abstract") or has("abstract-en") or has("acknowledgements") or chapters or has("symbols"){
    set page(..sheet,numbering:"i",number-align:center+bottom,footer-descent:10mm,header:none)
    counter(page).update(1)
    if has("abstract"){
      centered(title,size:16pt)
      v(18pt)
      grid(columns:(1fr,1fr),align:(left+top,right+top),[學生：#candidate],[指導教授：#private("supervisor")])
      v(18pt)
      centered([國立高雄科技大學#degree 班],size:14pt)
      v(9pt)
      fronthead([中文摘要])
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[關鍵詞：#meta.keywords_list.join("、")]}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      set text(font:latin-serif)
      centered(m("title_en"),size:16pt,face:latin-serif)
      v(18pt)
      grid(columns:(1fr,1fr),align:(left+top,right+top),[Student: #private("author_en")],[Advisors: #private("supervisor_en")])
      v(18pt)
      align(left,[#m("department_en")\ National Kaohsiung University of Science and Technology])
      v(9pt)
      fronthead([ABSTRACT])
      s("abstract-en")
      if meta.keywords_en_list.len()>0{parbreak();[Keywords: #meta.keywords_en_list.join(", ")]}
      pagebreak(weak:true)
    }
    if not meta.is_blind and has("acknowledgements"){fronthead([誌謝]);s("acknowledgements");pagebreak(weak:true)}
    if chapters{
      fronthead([目錄])
      show outline.entry:e=>{
        set text(font:face,size:12pt,weight:"regular")
        set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
        block(width:100%,above:if e.level==1{5pt}else{0pt},below:2pt,e)
      }
      outline(title:none,depth:3,indent:1em)
      pagebreak(weak:true)
    }
    context {
      if query(figure.where(kind:table)).len()>0{fronthead([表目錄]);outline(title:none,target:figure.where(kind:table));pagebreak(weak:true)}
      if query(figure.where(kind:image)).len()>0{fronthead([圖目錄]);outline(title:none,target:figure.where(kind:image));pagebreak(weak:true)}
    }
    if has("symbols"){fronthead([符號說明]);s("symbols");pagebreak(weak:true)}
  }
  if work or has("bibliography") or has("appendix") or has("biography"){
    set page(..sheet,numbering:"1",number-align:center+bottom,footer-descent:10mm,header:none)
    counter(page).update(1)
    let body-numbering=(..ns)=>{
      let n=ns.pos()
      let d=n.len()
      if d==1{[ #if ch{financial(n.first())}else{numbering("一",n.first())}、]}
      else if ch and d==2{numbering("一、",n.last())}
      else if ch and d==3{numbering("（一）",n.last())}
      else if d==4{numbering("1.",n.last())}
      else if d==5{numbering("(1)",n.last())}
      else if d>=6{numbering("<1>",n.last())}
      else{numbering("1.1",..n)}
    }
    set heading(numbering:body-numbering)
    show ref:it=>{
      let target=it.element
      if target!=none and target.func()==heading and target.numbering==body-numbering and it.form=="normal" and it.supplement==auto{
        let nums=counter(heading).at(target.location())
        let chapter=[第#numbering("一",nums.first())章]
        let name=if nums.len()==1{chapter}else if ch{
          let section=[第#numbering("一",nums.at(1))節]
          if nums.len()==2{chapter+section}else{chapter+section+numbering(body-numbering,..nums)}
        }else{[第 #numbering("1.1",..nums) 節]}
        link(it.target,name)
      }else{it}
    }
    show heading:set text(font:face,size:12pt,weight:"regular")
    show heading:set par(first-line-indent:0pt,leading:lead,spacing:0pt)
    show heading:set block(width:100%,above:8pt,below:6pt,sticky:true)
    show heading.where(level:1):set text(size:18pt,weight:"bold")
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set block(below:18pt)
    show heading.where(level:2):set text(size:16pt,weight:"bold")
    show heading.where(level:3):set text(size:14pt,weight:"bold")
    show heading.where(level:4):it=>pad(left:1em,it)
    show heading.where(level:5):it=>pad(left:2em,it)
    show heading.where(level:6):it=>pad(left:3em,it)
    show figure.where(kind:image):set figure(supplement:[圖],numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1",gap:6pt)
    show figure:set block(above:8pt,below:8pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:face,size:12pt)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(if it.kind==table{left}else{center},it))
    show figure.where(kind:table):set figure.caption(position:top)
    set table(inset:4pt,align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    let first=true
    for x in chunks{
      if x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true)}
        counter(footnote).update(0)
        first=false
      }
      x
    }
    if has("bibliography"){
      pagebreak(weak:true)
      fronthead([參考文獻])
      if has("bib_manual"){s("bib_manual")}
      let entries=slots.at("bib_entries",default:())
      let numbered=entries.enumerate().map(((i,e))=>e+(label:[#(i+1).],))
      if numbered.len()>0{oni-bib-default(mode:"grid",entries:numbered,leading:lead,entry-spacing:6pt)}
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附錄 #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      let ap=seq(s("appendix"))
      let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附錄 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[節])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附錄]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
      render-appendix(s("appendix"))
    }
    if not meta.is_blind and has("biography"){pagebreak(weak:true);fronthead([自傳]);s("biography")}
  }
}
