#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let doc=m("degree")=="doctor"
  let paper=m("edition")=="print"
  let degree=if doc{"博士"}else{"碩士"}
  let candidate=if meta.is_blind {""}else{meta.authors.map(a=>a.name).first(default:"")}
  let private(k)=if meta.is_blind {""}else{m(k)}
  let title=m("title")
  let face=zh-kai
  let sheet=(paper:"a4",margin:(top:2.5cm,bottom:2.5cm,left:3cm,right:2.5cm))
  let cover-sheet=(paper:"a4",margin:(top:1.27cm,bottom:2.5cm,x:2.5cm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=slots.body
  let chunks=seq(body)
  let chapters=chunks.any(x=>x.func()==heading)
  let work=body not in (none,[],[ ])
  let centered(c,size:14pt,face:face,weight:"regular",leading:5pt)=block(width:100%,{
    set par(first-line-indent:0pt,leading:leading,spacing:0pt,justify:false)
    align(center,text(font:face,size:size,weight:weight,c))
  })
  let mark=align(center+horizon,pdf.artifact(image("assets/watermark.jpg",width:8cm,height:8cm,fit:"stretch",alt:"中國醫藥大學浮水印")))
  let signature(n)=block(width:100%,{
    text(size:12pt,n)
    v(16pt)
    line(length:100%,stroke:.5pt)
  })
  set document(title:title,author:if candidate==""{()}else{(candidate,)})
  set text(font:face,size:14pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt)
  if paper{
    page(..sheet,numbering:none,header:none,footer:none,background:none,{
      set par(first-line-indent:0pt,spacing:0pt,leading:6pt)
      centered([中國醫藥大學],size:22pt)
      v(14pt)
      centered(m("department"),size:22pt,leading:10pt)
      v(14pt)
      centered(degree+"學位論文",size:22pt)
      v(1fr)
      centered(title,size:20pt,leading:8pt)
      if m("title_en")!=""{v(8pt);centered(m("title_en"),size:20pt,face:latin-serif,leading:8pt)}
      v(1fr)
      align(center,block(width:90%,{
        set text(size:18pt)
        grid(columns:(auto,1fr),column-gutter:8pt,row-gutter:16pt,align:left+top,
          [指導教授：],private("supervisor"),
          ..if private("co_supervisor")!=""{([共同指導教授：],private("co_supervisor"))}else{()},
          [研究生：],[#candidate 撰],
        )
      }))
      v(1fr)
      centered([中華民國#m("date")],size:20pt)
    })
  }
  page(..cover-sheet,numbering:none,header:none,footer:none,background:mark,{
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
    centered([中 國 醫 藥 大 學],size:22pt)
    v(24pt)
    centered([#m("department")#degree 學位論文],size:22pt,leading:9pt)
    v(1fr)
    centered(title,size:22pt,leading:8pt)
    if m("title_en")!=""{v(28pt);centered(m("title_en"),size:20pt,face:latin-serif,leading:8pt)}
    v(1fr)
    align(center,block(width:95%,{
      set text(font:face,size:20pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
      grid(columns:(auto,1fr),column-gutter:8pt,row-gutter:13pt,align:left+top,
        [指 導 教 授：],private("supervisor"),
        [#text(font:latin-serif,size:18pt,[Advisor:])],text(font:latin-serif,size:18pt,private("supervisor_en")),
        ..if private("co_supervisor")!=""{([共同指導教授：],private("co_supervisor"),[#text(font:latin-serif,size:18pt,[Co-Advisor:])],text(font:latin-serif,size:18pt,private("co_supervisor_en")))}else{()},
      )
    }))
    v(1fr)
    centered([研 究 生：#candidate],size:18pt)
    if private("author_en")!=""{v(14pt);centered(private("author_en"),size:18pt,face:latin-serif)}
    v(1fr)
    centered([中 華 民 國 #m("date")],size:24pt)
    v(20pt)
  })
  if not meta.is_blind and (candidate!="" or has("approval")){
    page(..sheet,numbering:none,header:none,footer:none,background:mark,{
      if has("approval"){s("approval")}else{
        set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
        centered([中國醫藥大學],size:20pt)
        v(8pt)
        centered(m("department"),size:18pt,leading:8pt)
        v(8pt)
        centered([學位考試],size:18pt)
        v(20pt)
        centered(title,size:16pt)
        if m("title_en")!=""{v(6pt);centered(m("title_en"),size:16pt,face:latin-serif)}
        v(18pt)
        [本論文係 #candidate 於中國醫藥大學#m("department") 完成之#degree 論文，經考試委員審查及口試合格，特此證明。]
        v(18pt)
        centered([考試委員],size:16pt)
        v(12pt)
        let members=private("committee").replace("；",";").split(";").filter(x=>x!="")
        grid(columns:(1fr,1fr),column-gutter:18pt,row-gutter:14pt,align:left+bottom,
          ..range(calc.max(6,members.len()+calc.rem(members.len(),2))).map(i=>signature(members.at(i,default:""))),
        )
        v(20pt)
        grid(columns:(auto,1fr),column-gutter:12pt,align:left+bottom,[系所主管],signature(private("director")))
        v(1fr)
        centered([中 華 民 國 #private("defense_date")],size:16pt)
      }
    })
  }
  if not meta.is_blind and (candidate!="" or has("ethics")){
    page(..sheet,numbering:none,header:none,footer:none,background:mark,{
      if has("ethics"){s("ethics")}else{
        set text(font:face,size:12pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:5pt)
        centered([中國醫藥大學研究生無違反學術倫理聲明書],size:16pt,weight:"bold")
        centered([CMU Graduate Student Academic Ethics Statement],size:14pt,face:latin-serif,weight:"bold")
        v(18pt)
        grid(columns:(auto,1fr,auto,1fr),column-gutter:6pt,align:left+top,[立聲明書人／Name：],candidate,[學號／ID.NO：],private("student_id"))
        [系所／Department：#m("department")]
        parbreak()
        [於撰寫學位論文：#title]
        v(6pt)
        [期間，遵守指導教授指示，不抄襲或剽竊他人之論述，並已瞭解抄襲及剽竊論文之定義。因此，凡引述他人之著作或圖表，皆在論文詳實註明出處，絕未涉及抄襲或剽竊等違反學術倫理之情事。如有違反，本人願意負相關法律責任，並無條件同意依「學位授予法」第7-2條規定，註銷本人之學位證書，絕無異議。]
        v(8pt)
        text(font:latin-serif,[I understand the definition of plagiarism and I declare that the citations and the charts in the thesis I adopted from others’ works have no plagiarism or violations of academic ethics. I should take legal liability for this and I completely agree to withdraw the Master/Doctor degree granted by China Medical University if any violation of academic ethics in the thesis is confirmed true.])
        v(12pt)
        grid(columns:(auto,1fr,auto),column-gutter:6pt,align:left+bottom,[聲明人(Student)：],signature(candidate),[(親筆簽名 Signature)])
        v(10pt)
        [聲明日期(Date)：　　 年(Y)　　 月(M)　　 日(D)]
        v(12pt)
        [本人為 #candidate 之指導教授，經檢視其論文內容，確實無抄襲或剽竊之行為。]
        text(font:latin-serif,[To the best of my knowledge, this thesis has no plagiarism or violations of academic ethics.])
        v(10pt)
        grid(columns:(auto,1fr,auto),column-gutter:6pt,align:left+bottom,[指導教授(Advisor)：],signature(private("supervisor")),[(親筆簽名 Signature)])
        v(10pt)
        [聲明日期(Date)：　　 年(Y)　　 月(M)　　 日(D)]
        v(1fr)
        text(size:10pt,[＊本聲明書正本請與學位考試申請文件一併附上，影本請裝訂於紙本論文內。])
        text(size:10pt,font:latin-serif,[The original statement should be included in your thesis defense application; the copy should be included in your thesis.])
        align(right,text(size:9pt,[1080926更新]))
      }
    })
  }
  let fronthead(t,en,listed:true)={
    show heading:it=>{
      centered(it.body,size:18pt,weight:"bold")
      centered(en,size:14pt,face:latin-serif)
    }
    heading(t,numbering:none,outlined:listed)
    v(12pt)
  }
  if has("acknowledgements") or has("abstract") or has("abstract-en") or chapters{
    set page(..sheet,numbering:"I",number-align:center+bottom,footer-descent:8mm,header:none,background:mark)
    counter(page).update(1)
    if not meta.is_blind and has("acknowledgements"){fronthead([誌謝辭],[Dedication or Acknowledgments]);s("acknowledgements");pagebreak(weak:true)}
    if has("abstract"){
      fronthead([摘要（中文）],[Chinese Abstract])
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[關鍵詞：#meta.keywords_list.join("、")]}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      fronthead([摘要（英文）],[English Abstract])
      {set text(font:latin-serif,size:14pt);s("abstract-en");if meta.keywords_en_list.len()>0{parbreak();[Keywords: #meta.keywords_en_list.join(", ")]}}
      pagebreak(weak:true)
    }
    if chapters{
      fronthead([目次],[List of Contents],listed:false)
      show outline.entry:e=>{
        set text(font:face,size:14pt,weight:"regular")
        set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
        block(width:100%,above:if e.level==1{6pt}else{0pt},below:2pt,e)
      }
      outline(title:none,depth:3,indent:1em)
      pagebreak(weak:true)
    }
    context {
      let figs=query(figure.where(kind:image)).len()>0
      let tabs=query(figure.where(kind:table)).len()>0
      if figs or tabs {
        fronthead([圖表目次],[List of Figures/Tables])
        if figs{centered([圖次],size:14pt);outline(title:none,target:figure.where(kind:image))}
        if tabs{centered([表次],size:14pt);outline(title:none,target:figure.where(kind:table))}
        pagebreak(weak:true)
      }
    }
  }
  if work or has("bibliography") or has("appendix"){
    set page(..sheet,numbering:"1",number-align:center+bottom,footer-descent:8mm,header:none,background:mark)
    counter(page).update(1)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[第#numbering("一",n.first())章]}else if n.len()==2{[第#numbering("一",n.last())節]}else{numbering("1.1",..n)}})
    show heading:set text(font:face,size:14pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:7pt,spacing:0pt)
    show heading:set block(width:100%,above:12pt,below:8pt,sticky:true)
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:2):set text(size:16pt)
    show figure.where(kind:image):set figure(supplement:[圖],numbering:"1",gap:6pt)
    show figure.where(kind:table):set figure(supplement:[表],numbering:"1",gap:6pt)
    show figure:set block(above:8pt,below:8pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:face,size:12pt)
    show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
    show figure.caption:it=>block(width:100%,sticky:it.kind==table,align(center,it))
    show figure.where(kind:table):set figure.caption(position:top)
    set table(inset:4pt,align:left+top)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    let first=true
    for x in chunks{
      if x.func()==heading and x.at("depth",default:1)==1{if not first{pagebreak(weak:true)};first=false}
      x
    }
    if has("bibliography"){
      pagebreak(weak:true)
      fronthead([參考書目],[Bibliographies/References])
      if has("bib_manual"){s("bib_manual")}
      let entries=slots.at("bib_entries",default:())
      let group(zh)=entries.filter(e=>if zh{e.lang=="zh"}else{e.lang!="zh"})
      let kinds=(
        (zh:"圖書",en:"Books",types:("book","chapter","entry","entry-dictionary","entry-encyclopedia")),
        (zh:"期刊論文",en:"Journal Articles",types:("article-journal","article-magazine","article-newspaper","article")),
        (zh:"網路資源",en:"Electronic Resources",types:("webpage","post","post-weblog")),
      )
      let known=kinds.map(k=>k.types).flatten()
      for is-zh in (true,false){
        let list=group(is-zh)
        if list.len()>0{
          block(above:10pt,below:6pt,sticky:true,text(weight:"bold",if is-zh{[1. 中文部分]}else{[2. 西文部分 English]}))
          for (i,k) in kinds.enumerate(){
            let rows=list.filter(e=>e.type in k.types)
            if rows.len()>0{
              block(above:6pt,below:4pt,sticky:true,[(#(i+1)) #if is-zh{k.zh}else{k.en}])
              oni-bib-default(mode:"grid",entries:rows,leading:6pt,entry-spacing:6pt)
            }
          }
          let others=list.filter(e=>e.type not in known)
          if others.len()>0{
            block(above:6pt,below:4pt,sticky:true,[(4) #if is-zh{[其他]}else{[Others]}])
            oni-bib-default(mode:"grid",entries:others,leading:6pt,entry-spacing:6pt)
          }
        }
      }
    }
    if has("appendix"){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附錄 #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      let ap=seq(s("appendix"))
      if not ap.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading([附錄],numbering:none,outlined:true)}
      s("appendix")
    }
  }
}
