#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let s(k)=slots.at(k,default:[])
  let value(k)=meta.at(k,default:"")
  let title0=value("title")
  let black=latin-serif.slice(0,2)+zh-sans
  set document(title:title0,author:())
  let official-mark=place(top+left,dx:308.2pt,dy:454.65pt,
    move(dx:-353.52pt,dy:-25.15pt,rotate(-45deg,origin:center,reflow:false,
      block(width:707.05pt,height:50.3pt,align(center+horizon,
        scale(x:88.38%,y:100%,origin:top+left,reflow:true,
          box(width:800.1pt,text(font:zh-kai,size:50pt,fill:rgb("#bfbfbf").transparentize(50%),
            top-edge:50pt,bottom-edge:0pt)[河南省教育科学规划领导小组办公室])))))))
  set page(paper:"a4",margin:(left:45.7pt,right:45.58pt,top:72.5pt,bottom:72pt),background:official-mark)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(leading:9.5pt,spacing:9.5pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:10.5pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  v(7.95pt)
  block(above:0pt,below:0pt,pad(left:44.4pt,text(font:black,size:16pt,top-edge:16pt)[附件 5]))
  v(16.55pt)
  block(width:100%,above:0pt,below:0pt,align(center,text(font:zh-serif,size:22pt,weight:"bold",top-edge:22pt)[河南省教育科学规划重点课题]))
  v(8pt)
  block(width:100%,above:0pt,below:0pt,align(center,text(font:zh-serif,size:22pt,weight:"bold",top-edge:22pt)[设计论证活页]))
  v(40.35pt)
  let outputs=range(1,5).map(i=>{
    let prefix="output"+str(i)+"_"
    let date=value(prefix+"date")
    let level=value(prefix+"level")
    let kind=value(prefix+"type")
    let name=value(prefix+"title")
    let serial=if (name,kind,level,date).any(v=>v!="") {str(i)} else {""}
    (serial,name,kind,level,date)
  })
  context {
    let heights=outputs.map(row=>{
      let widths=(35.6pt,187.5pt,58.6pt,61.4pt,106.4pt)
      let h=row.zip(widths).map(((v,w))=>measure(block(width:w,text(size:12pt,v))).height+9pt).fold(31.7pt,calc.max)
      h
    })
    let title-height=calc.max(31.7pt,measure(block(width:493.1pt,
      text(font:black,size:15pt,[项目名称：#title0]))).height+9pt)
    table(columns:(46.5pt,198.4pt,69.5pt,72.3pt,117.3pt),rows:(title-height,31.7pt,31.7pt)+heights,
      stroke:.5pt,inset:(x:5.45pt,top:5.2pt,bottom:3.8pt),align:left+horizon,
      table.cell(colspan:5,text(font:black,size:15pt,top-edge:15pt,bottom-edge:0pt)[项目名称：#title0]),
      table.cell(colspan:5,align:center+horizon,text(font:black,size:15pt,top-edge:15pt,bottom-edge:0pt)[预期研究成果]),
      text(size:12pt,top-edge:12pt,bottom-edge:0pt)[序号],text(size:12pt,top-edge:12pt,bottom-edge:0pt)[成果名称],text(size:12pt,top-edge:12pt,bottom-edge:0pt)[成果形式],text(size:12pt,top-edge:12pt,bottom-edge:0pt)[成果等级],text(size:12pt,top-edge:12pt,bottom-edge:0pt)[完成时间],
      ..outputs.flatten(),
    )
  }
  parbreak()
  let rows=(
    ("选题说明",[选题所研究的具体问题、研究视角和核心概念（300 字以内）。],"topic-statement"),
    ("选题依据",[国内外相关研究的学术史梳理及研究动态（略写）；本课题相对于已有研究的独到学术价值和应用价值等。],"rationale"),
    ("研究内容",[本课题的研究对象、主要目标、总体框架、重点难点、研究计划及其可行性等。（框架思路要列出研究提纲或目录）],"body"),
    ("创新之处",[在学术观点、研究方法等方面的特色和创新。],"innovation"),
    ("预期成果",[成果形式、宣传转化及预期学术价值和社会效益等。（略写）],"outcomes"),
    ("参考文献",[开展本课题研究的主要中外参考文献。（略写）],"bibliography"),
  )
  let note1=[活页文字表述中不得直接或间接透露个人信息或相关背景资料，否则取消参评资格。]
  let note2=[项目名称要与《申请书》一致，一般不加副标题。申请人的前期成果不列入参考文献。]
  let note3=[研究基础不得出现成果名称或项目名称、作者或负责人姓名、单位、刊物或出版社名称、发表时间或刊期等。]
  let note4=[本表用 A4 版面排版，一般为 8 个页面。正文请用合适字号行距排版，各级标题可用黑体字。可加页。]
  context {
    let filled=rows.any(r=>measure(block(width:493pt,s(r.last()))).height > .1pt) or slots.bib_entries.len() > 0
    block(width:100%,height:if filled {auto} else {262.1pt},breakable:filled,
      above:0pt,below:0pt,stroke:.5pt,inset:(left:5.45pt,right:5.45pt,top:3.5pt,bottom:10pt),{
        block(above:0pt,below:7.5pt,sticky:true,{
          set text(weight:"bold")
          par(first-line-indent:(amount:30pt,all:true),leading:5.5pt,spacing:5.5pt)[本活页参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求逻辑清晰，层次分明，内容翔实，排版规范。]
        })
        for (i,(head,prompt,key)) in rows.enumerate() {
          let h=text(weight:"bold",str(i+1)+"."+head+"：")
          if filled {
            block(sticky:true,above:0pt,below:9.5pt,h)
            if key=="bibliography" {render-bib(s(key))} else {s(key)}
          } else {
            block(above:0pt,below:if i==4 {14.6pt} else {9.5pt},par[#h#prompt])
          }
        }
    })
  }
  parbreak()
  v(11.1pt)
  set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
  set par(leading:20.7pt,spacing:20.7pt)
  block(above:0pt,below:20.7pt,pad(left:7.95pt,[说明：1. #note1]))
  block(above:0pt,below:20.7pt,pad(left:52.95pt,[#text("2. ")#note2]))
  context {
    let filled=rows.any(r=>measure(block(width:493pt,s(r.last()))).height > .1pt) or slots.bib_entries.len() > 0
    if not filled {pagebreak(weak:true); v(10.4pt)}
  }
  block(above:0pt,below:20.7pt,pad(left:35.4pt,par(hanging-indent:15pt)[#text("3. ")#note3]))
  block(above:0pt,below:0pt,pad(left:35.4pt,par(hanging-indent:15pt)[#text("4. ")#note4]))
}
