#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let blind=meta.at("is_blind",default:false)
  let team=if blind {()} else {meta.at("authors",default:())}
  let abs=s("abstract")
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:65.5pt,right:70pt,top:79.7pt,bottom:91.6pt),
    header-ascent:32%,header:context {
      if counter(page).get().first() != 1 {pad(left:11.1pt,line(length:442.2pt,stroke:.45pt))}
    },
    footer-descent:8.2%,footer:context pad(left:4.5pt,align(center,text(font:latin-serif,size:9pt,counter(page).display("1")))))
  set text(font:zh-serif,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:11.75pt,spacing:11.75pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let pick(a,k)=str(a.at(k,default:""))
  let cells(a)=(
    pick(a,"name"),
    pick(a,"birth_month"),
    pick(a,"position"),
    a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="").join("；"),
    pick(a,"project_task"),
  )
  pad(left:.9pt,right:-3.6pt,{
    set text(font:zh-serif,size:12pt,top-edge:12pt)
    set par(justify:false,leading:8pt,spacing:8pt)
    let rest=range(calc.max(0,14 - team.len())).map(i=>([],[],[],[],[]))
    table(columns:(61.1pt,63.9pt,56.7pt,106.3pt,174.5pt),
      rows:(32pt,38.5pt) + team.map(_=>auto) + rest.map(_=>26pt),
      stroke:.5pt,align:center+horizon,inset:(x:3pt,y:7pt),
      table.header(table.cell(colspan:5,[项目组其他成员（不超过 14 人）]),[姓名],[出生年月],[职称],[所在单位],[项目分工]),
      ..(team.map(cells)+rest).flatten())
  })
  pagebreak(weak:true)
  let field(t,content0,height0,spacer:0pt,before:0pt)={
    if before>0pt {v(before)}
    let filled=has(content0)
    block(width:100%,height:if filled {auto} else {height0},breakable:filled,
      above:0pt,below:0pt,stroke:.5pt,inset:(x:5.5pt,top:4.6pt,bottom:8pt),{
        if spacer>0pt {
          place(top + left,dx:-5.5pt,dy:20.9pt,line(length:459.8pt,stroke:.5pt))
          v(spacer)
        }
        block(width:100%,above:0pt,below:12pt,sticky:filled,t)
        if filled {content0}
      })
  }
  let note(it)=text(font:zh-kai,it)
  field([项目摘要#note[（800 字以内）]],abs,626.8pt,before:43.6pt)
  pagebreak(weak:true)
  field([1.项目的立项依据#note[（结合国际和国内相关领域现状及发展动态，阐述项目的重要意义和必要性，重点说明项目对于依托实验室围绕研究方向开展学科建设的支撑促进作用。3000 字以内）]],s("body"),651.1pt,spacer:25.5pt)
  pagebreak(weak:true)
  field([2.项目的主要内容、研究目标，以及拟解决的科学问题和技术难题#note[（3000 字以内）]],s("goals"),625.6pt)
  pagebreak(weak:true)
  field([3.拟采取的研究方案及可行性分析#note[（包括研究方法、技术路线、关键技术等说明，2000 字以内）]],s("methods"),625.6pt)
  pagebreak(weak:true)
  field([4.本项目的特色与创新之处],s("innovation"),625.6pt)
  pagebreak(weak:true)
  field([5.研究计划及预期研究成果],s("plan"),625.6pt)
  pagebreak(weak:true)
  let base=if blind {[]} else {s("research-background")}
  let refs=s("bibliography")
  let basis=if has(base) or has(refs) {
    if has(base) {base}
    if has(refs) {render-bib(refs)}
  } else {[]}
  field([6.研究基础#note[（与本项目相关的研究工作积累和已取得的研究工作成绩）]],basis,625.6pt)
  pagebreak(weak:true)
  field([7.工作条件#note[（说明利用依托实验室设备和资源的计划和方案）]],s("facility"),625.6pt)
}
