#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let m(k)=meta.at(k,default:"")
  let monthly=m("report_kind")=="月报"
  let ordinal=if m("number")=="" {1} else {
    if m("number").match(regex("^[1-9][0-9]?$"))!=none {int(m("number"))} else {1}
  }
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let gap=8pt
  set document(title:meta.title,author:names)
  let folio=context align(center,text(size:9pt,counter(page).display("1")))
  set page(paper:"a4",margin:(left:29mm,right:29mm,top:26mm,bottom:24mm),header:none,footer:folio,numbering:none)
  counter(page).update((if monthly {40} else {16}) + ordinal - 1)
  set text(font:song,lang:"zh",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:true)
  align(center,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    text([怀化职业技术学院#linebreak()学生岗位实习#if monthly [月报表] else [周报表]],size:17pt,font:hei,weight:"bold")
  })
  v(3mm)
  grid(columns:(1fr,1fr),
    if named {[学生姓名： #names.join([、])]} else {[]},
    [记录日期： #m("date")])
  v(2mm)
  let stroke=.5pt+black
  table(columns:(27mm,1fr,23mm,22mm),stroke:stroke,inset:5pt,
    if monthly {[起止时间]} else {[时　间]},m("period"),
    if monthly {[实习月份]} else {[实习周]},
    [第#ordinal#if monthly [月] else [周]])
  if monthly {
    table(columns:(27mm,1fr),stroke:stroke,inset:5pt,
      [岗位或工作内容是否变动及变动情况],table.cell(align:left+top,m("changes")))
  }
  table(columns:if monthly {(1fr,)} else {(23mm,1fr)},inset:5pt,stroke:stroke,
    ..if monthly {()} else {([本周工作主要内容],)},
    table.cell(align:left+top,breakable:true,{
    if monthly {text(if monthly {[对本月主要工作（或学习）内容描述、总结、自我评价，并写出心得体会、实习工作或教学工作建议等]} else {[]},weight:"bold")}
    show heading: set text(size:12pt,font:hei,weight:"bold")
    show heading: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    set heading(numbering:"1.1")
    show figure.caption: set par(leading:4pt,spacing:4pt,justify:false)
    slots.body
    if slots.bibliography not in (none,[]) {heading(numbering:none,[参考文献]);render-bib(slots.bibliography)}
  }))
  if monthly and named {
    table(columns:(27mm,1fr),stroke:stroke,inset:5pt,
      [校外兼职指导教师评语],block(height:29mm,align(bottom+right,[校外兼职指导教师签字：#linebreak()年　月　日])))
  } else if not monthly {
    for (label,body) in (([工作、学习和生活的主要收获与体会],m("experience")),([与校内专业指导教师联系情况],if named {m("teacher")} else {""}),([与辅导员联系情况],if named {m("counselor")} else {""}),([其他],m("other"))) {
      if named or label in ([其他],[工作、学习和生活的主要收获与体会]) {
        table(columns:(23mm,1fr),inset:5pt,stroke:stroke,label,table.cell(align:left+top,breakable:true,if body!="" {body} else {v(12mm)}))
      }
    }
  }
  text(size:9pt,if monthly {[注：1、根据需要可按本表格式加页；#linebreak()2、该表由学生每月总结一份，给校外兼职指导教师批阅后，保存于《手册》中。]} else {[注：该表由学生每周记录一张。]})
}
