#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let v0(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let choice=meta.at("project_type",default:"social_general")
  let ordinary=choice=="education_general"
  let youth=choice=="social_youth"
  let title=if ordinary {"上海市教育科学研究一般项目论证活页"} else if youth {"上海市哲学社会科学规划教育学青年项目论证活页"} else {"上海市哲学社会科学规划教育学一般项目论证活页"}
  let tt=v0("title")
  set document(title:tt,author:())
  let black=latin-serif.slice(0,2)+zh-sans
  let top-m=if ordinary {42.55pt} else {104.9pt}
  let fy=if ordinary {772.3pt} else {762pt}
  let fx=if ordinary {299.5pt} else {231.95pt}
  set page(paper:"a4",margin:(left:57.6pt,right:61.72pt,top:top-m,bottom:if ordinary {70.9pt} else {85.7pt}),
    background:context place(top+left,dx:fx - 15pt,dy:fy,box(width:30pt,align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,str(counter(page).get().first()))))))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,overhang:false)
  set par(leading:if ordinary {20.7pt} else {8.8pt},spacing:if ordinary {20.7pt} else {8.8pt})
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
  let head(size,it)=text(font:black,size:size,top-edge:size,bottom-edge:0pt,it)
  let design=(
    ("选题依据","国内外相关研究的学术史梳理及研究动态；本项目相对已有研究的独到学术价值和应用价值等。","rationale"),
    ("研究内容","本项目的研究对象、总体框架、重点难点、主要目标等。","body"),
    ("思路方法","本项目研究的基本思路、具体研究方法、研究计划及其可行性等。","methodology"),
    ("创新之处","在学术思想、学术观点、研究方法等方面的特色和创新。","innovation"),
    ("预期成果","成果形式、使用去向及预期社会效益等。","outcomes"),
    ("参考文献","开展本项目研究的主要中外参考文献。","bibliography"),
  )
  let foundations=(
    ("学术简历","项目负责人的主要学术简历、学术兼职，在相关研究领域的学术积累和贡献等。","academic-profile"),
    ("研究基础","项目负责人前期相关研究成果、核心观点及社会评价等。","research-foundation"),
    ("承担项目","负责人承担的各级各类科研项目情况，包括项目名称、资助机构、资助金额、结项情况、研究起止时间等。","prior-projects"),
    ("与已承担项目或博士论文的关系","凡以各级各类项目或博士学位论文（博士后出站报告）为基础申报的项目，须阐明已承担项目或学位论文（报告）与本项目的联系和区别。","project-relationship"),
    ("条件保障","完成本项目研究的时间保证、资料设备等科研条件。","research-conditions"),
  )
  let frame(items,found:false)=context {
    let fw=if ordinary and found {458pt} else {467.8pt}
    let lead=if ordinary {20.7pt} else if found {8.8pt} else {8.8pt}
    let filled=items.any(r=>measure(block(width:fw - 10.8pt,s(r.last()))).height > .1pt) or (not found and slots.bib_entries.len() > 0)
    let blank-height=if found {if ordinary {560pt} else {588pt}} else {if ordinary {620pt} else {519pt}}
    let min-h=if filled {auto} else {blank-height}
    block(width:fw,height:min-h,breakable:filled,above:0pt,below:0pt,stroke:.5pt,
          inset:(left:5.4pt,right:5.4pt,top:if ordinary {9.35pt} else {3.5pt},bottom:9pt),{
      if filled {
        set par(leading:lead,spacing:lead)
        for (i,(h,_,key)) in items.enumerate() {
          block(above:0pt,below:lead,sticky:true,text(font:zh-kai,size:10.5pt,weight:if found {"bold"} else {"regular"},"（"+str(i+1)+"）"+h+"："))
          if key=="bibliography" {render-bib(s(key))} else {s(key)}
        }
      } else {
        let detail=items.enumerate().map(((i,(h,n,_)))=>{
          let a="（"+str(i+1)+"）"+h+"："
          [#text(weight:if found {"bold"} else {"regular"},a)#n]
        }).join()
        set text(font:zh-kai)
        par(leading:lead,spacing:lead,first-line-indent:(amount:if found {0pt} else {15.8pt},all:true))[#detail（限#(if found {" 2000 "} else {" 6000 "})字以内）]
      }
    })
  }
  v(if ordinary {1.8pt} else {4.85pt})
  block(width:100%,above:0pt,below:0pt,
    if youth {pad(left:26.6pt,head(16pt,title))}
    else {align(center,move(dx:3.92pt,head(if ordinary {15pt} else {16pt},title)))})
  v(if ordinary {12pt} else {45.05pt})
  block(width:100%,above:0pt,below:0pt,sticky:true,pad(left:26.6pt,head(15pt,[一、项目名称（必填）：#tt])))
  v(if ordinary {15.3pt} else {38.9pt})
  frame(design)
  pagebreak(weak:true)
  v(if ordinary {50.25pt} else {5.6pt})
  block(above:0pt,below:0pt,sticky:true,pad(left:26.6pt,head(15pt,[二、研究基础和条件保障])))
  v(if ordinary {37.25pt} else {26pt})
  frame(foundations,found:true)
  pagebreak(weak:true)
  v(if ordinary {6.5pt} else {5.6pt})
  block(above:0pt,below:0pt,sticky:true,pad(left:21.3pt,head(15pt,[三、预期研究成果])))
  v(if ordinary {10pt} else {10.9pt})
  let table-rows(k,n)=range(1,n+1).map(i=>{
    let prefix=k+str(i)+"_"
    let line=("date","title","type").map(f=>v0(prefix+f))
    (if line.any(t=>t!="") {str(i)} else {""},..line)
  })
  let result-table(ws,rows,final:false)=context {
    let heights=rows.map(row=>row.zip(ws).map(((val,w))=>{
      measure(block(width:w - 10.8pt,text(size:10.5pt,val))).height+5pt
    }).fold(31.7pt,calc.max))
    let labels=if final {("序号","完成时间","最终成果名称","成果形式")} else {("序号",[研究阶段#linebreak()（起止时间）],"阶段成果名称","成果形式")}
    table(columns:ws,rows:(if final {(31.7pt,31.7pt)} else {(39.1pt,)})+heights,
      stroke:.5pt,inset:(x:5.4pt,top:2.5pt,bottom:2.5pt),align:center+horizon,
      table.header(..(if final {(table.cell(colspan:4,text(size:10.5pt,weight:"bold")[最终研究成果]),)} else {()}),
      ..labels.map(l=>text(weight:"bold",l))),..rows.flatten())
  }
  block(above:0pt,below:0pt,pad(left:7.9pt,{
    block(above:0pt,below:0pt,breakable:true,result-table((52.35pt,83.1pt,239.95pt,92.4pt),table-rows("stage",if ordinary {9} else {7})))
    block(above:0pt,below:0pt,breakable:true,result-table((52.35pt,78.95pt,244.1pt,92.4pt),table-rows("final",4),final:true))
  }))
  v(10pt)
  pad(left:21.3pt,{
    set text(size:12pt,top-edge:12pt)
    set par(leading:3pt,spacing:3pt)
    block(above:0pt,below:3pt,sticky:true,head(12pt,[说明：]))
    for (i,n) in (
      "活页内项目名称必须填写完整，且与《申请书》一致，一般不加副标题。",
      "活页文字表述中不得直接或间接透露个人信息或相关背景资料，相关信息用“×××”代替。否则取消参评资格。",
      "前期相关研究成果只填成果名称、成果形式（如论文、专著、研究报告等），不得填写作者姓名、单位、刊物或出版社名称、发表时间或刊期等。申请人承担的已结项或在研项目、与本项目无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。",
    ).enumerate() {
      block(above:0pt,below:3pt,par(first-line-indent:(amount:21pt,all:true))[#text(str(i+1)+".")#n])
    }
  })
}
