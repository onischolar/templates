#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let g(k,d:"")=str(meta.at(k,default:d))
  let private(k)=if blind{""}else{g(k)}
  let avg=private("average")
  let average=if avg!="" and avg.match(regex("^[0-9]+$"))!=none{avg+".0"}else{avg}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let ff=zh-serif+latin-serif
  let ss=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(y:25.4mm,x:31.75mm),numbering:none,header:none,footer:none)
  let no(c)={set par(first-line-indent:0pt,justify:false);c}
  let ctr(c,size:18pt,face:ss,w:"regular")=no(align(center,text(c,size:size,font:face,weight:w)))
  let rule(c)=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),no(c))
  let rowlabel(label,c)=(no(label),rule(c))
  let mb()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set text(font:ff,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  page(..sheet,{
    v(23pt)
    align(center,image("official-emblem.png",width:183pt))
    v(32pt);ctr([生命科学学院],size:36pt)
    v(45pt);ctr([实 验 报 告 册],size:26pt,w:"bold")
    v(1fr)
    align(center,block(width:76%,{
      set text(size:14pt,weight:"bold",font:ff)
      grid(columns:(117pt,1fr),row-gutter:14pt,align:left,
        ..(rowlabel([课 程 名 称：],g("course")),
          rowlabel([实 验 学 期：],[#g("year_from") 至 #g("year_until") 学年第 #g("term") 学期]),
          rowlabel([专　　　业：],private("major")),rowlabel([班　　　级：],private("class_name")),
          rowlabel([学 生 姓 名：],names.join("、")),rowlabel([学 生 学 号：],private("student_id")),
          rowlabel([指 导 教 师：],private("instructor")),rowlabel([报 告 成 绩：],private("overall"))).flatten())
    }))
    v(23pt)
  })
  page(..sheet,{
    v(44pt);ctr([说　明],size:20pt,face:ff)
    v(28pt)
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    enum(
      [电子实验报告填写完成后，转换为 PDF 格式提交评阅。],
      [各份报告按实验编号从小到大整理。],
      [规范填写封面资料。],
      [每项实验单独使用一张已填写的抬头页，内容较长时增设抬头页和附页。],
      [报告一般包括实验目的、原理、器材、步骤、结果和讨论；如需手绘，可签名及学号后扫描插入。],
      [编号等数字位置以阿拉伯数字填写。],
      [填写末尾的实验项目一览表，项目名称与课程大纲一致。],
    )
  })
  set heading(numbering:"1.1")
  show heading:it=>block(sticky:true,above:8pt,below:6pt,no(text(it,font:ss,weight:"bold")))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let labs=n=>g("project_name_"+str(n),d:if n==1{meta.title}else{""})
  let report(n,c)={
    let anchor=label("experiment-first-"+str(n))
    page(..sheet,margin:(top:40mm,bottom:25.4mm,x:31.75mm),header-ascent:12pt,header:context {
      let first-page=locate(anchor).page()
      if here().page()!=first-page{
        rule(ctr([实　验　报　告　附　页],size:20pt,w:"bold"))
      }
    },{
      [#metadata(none) #anchor]
      // The official Word header is ordinary first-page content; reserve only the continuation heading on later pages.
      v(-30pt)
      block(breakable:false,{
        grid(columns:(1fr,1.65fr,1fr),align:horizon,
          text([实验编号： #n],size:12pt),
          rule(ctr([四川师大　实验报告],size:18pt,w:"bold")),
          align(right,no(if private("date")==""{[　年　月　日]}else{private("date")}))
        )
        v(13pt)
        grid(columns:(1fr,1fr),column-gutter:18pt,row-gutter:15pt,
          [生命科学学院　#private("cohort") 级 #private("class_name") 班],
          rule([实验名称：#labs(n)]),
          rule([姓名：#names.join("、")]),rule([成绩：#private("project_score_"+str(n))]),
          rule([同组人：#private("partners")]),rule([指导老师：#private("instructor")])
        )
        v(2pt);line(length:100%,stroke:.9pt)
      })
      c
      if n==1 and slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
    })
  }
  report(1,slots.body)
  for n in range(2,11){
    let k="project-"+str(n)
    if k in slots{report(n,slots.at(k))}
  }
  page(..sheet,{
    v(154pt)
    ctr([本实验课程开设的实验项目一览表],size:20pt,w:"bold")
    v(26pt)
    no(table(columns:(42pt,1fr,84pt),align:center+horizon,stroke:.5pt,inset:(x:5pt,y:8pt),
      table.header([序号],[实验名称],[实验报告 \ 成　　绩]),
      ..range(1,11).map(n=>(str(n),if n==1 and g("project_name_1")==""{[] }else{labs(n)},private("project_score_"+str(n)))).flatten(),
      table.cell(colspan:2,[实验报告平均成绩 \ #text([(保留一位小数)],size:9pt)]),average,
    ))
  })
  page(..sheet,align(center+horizon,image("official-emblem.png",width:253pt)))
}
