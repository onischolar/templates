#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let professional=meta.at("degree",default:"academic")=="professional"
  let blind=meta.at("is_blind",default:false)
  let private(k)=if blind {""} else {meta.at(k,default:"")}
  let title0=meta.at("title",default:"")
  let names=if blind {""} else {meta.at("authors",default:()).map(a=>a.at("name",default:"")).filter(v=>v!="").join("、")}
  let black=latin-serif.slice(0,2)+zh-sans
  set document(title:title0,author:())
  set page(paper:"a4",margin:(left:63pt,right:65.08pt,top:84.8pt,bottom:85.9pt))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let put(x,y,v,sz:14pt,face:zh-serif,weight:"regular")=place(top+left,dx:x - 63pt,dy:y - 84.8pt - sz,
    text(font:face,size:sz,weight:weight,top-edge:sz,bottom-edge:0pt,v))
  put(236.8pt,164.4pt,"南通大学",sz:26pt,face:black)
  put(84.8pt,217.9pt,if professional {"专业学位硕士研究生学位论文开题报告"} else {"学术学位硕士研究生学位论文开题报告"},sz:24pt,face:black)
  let firstrows=(("论　文　题　目",title0),("学　　　　　号",private("student_number")),("姓　　　　　名",names),
    (if professional {"校　内　导　师"} else {"指　导　教　师"},private("advisor")))
  let extrows=if professional {(("校　外　导　师",private("external_advisor")),)} else {()}
  let lastrows=(("所　属　学　院",private("college")),("专　业　名　称",private("program")),
    ("研　究　方　向",private("direction")),("入　学　年　月",private("intake")))
  let rows=firstrows+extrows+lastrows
  let date0=if private("form_date")=="" {"年　月　日"} else {private("form_date")}
  context {
    let fixed=(323.7pt,361.1pt,398.4pt,435.8pt,473.1pt,510.5pt,547.8pt,585.2pt,622.5pt)
    let written(v)=block(width:210.6pt,text(size:14pt,top-edge:14pt,bottom-edge:0pt,v))
    let heights=rows.map(r=>calc.max(0pt,measure(written(r.last())).height - 14pt))
    let extra=heights.sum()
    let reclaim=calc.min(extra,54pt)
    let date-y=(if professional {762pt} else {724.6pt}) + extra - reclaim
    if date-y <= 815pt and measure(text(size:15pt,date0)).width <= 270pt {
      let delta=-reclaim
      for (i,((label,v),h0)) in rows.zip(heights).enumerate() {
        let y=fixed.at(i) + delta
        put(134.2pt,y,label)
        place(top+left,dx:181.2pt,dy:y + 11.5pt + h0 - 84.8pt,line(length:210.6pt,stroke:.5pt))
        if v!="" {place(top+left,dx:181.2pt,dy:y - 98.8pt,written(v))}
        delta+=h0
      }
      put(222.9pt,date-y,[填表日期　#date0],sz:15pt,face:black)
      box(height:1pt)
      pagebreak()
    } else {
      put(134.2pt,323.7pt,"填写信息见封面续页。")
      box(height:1pt)
      pagebreak()
      align(center,text(size:18pt,weight:"bold")[开题报告封面（续）])
      for (label,v) in rows {block(breakable:true,above:8pt,[#label：#v])}
      block(above:14pt,[填表日期　#date0])
      pagebreak(weak:true)
    }
  }
  put(267.8pt,120.4pt,"说　明",sz:16pt,weight:"bold")
  v(96.3pt)
  pad(left:9.1pt,right:9.1pt,{
    set par(leading:23pt,spacing:23pt)
    [1．格式采用小四、宋体字体，行距为固定值 18 磅，A4 纸双面打印。要求字迹清晰，文句通顺，最后一页的内容用黑色水笔填写。]
    parbreak()
    [2．论文工作计划所列各栏内容要详细填写、要求重点突出。]
    parbreak()
    [3．研究生将此表完成后，交到所在学院研究生教务办公室审核通过后，方可进入撰写学位论文阶段。此表作为中期考核内容之一。]
    parbreak()
    [4．研究生毕业前，由学院将此表存入研究生个人档案，交档案馆归档。]
  })
  pagebreak()
  let folio= context {
    let marker=query(<ntu-narrative-start>).at(0,default:none)
    let first=if marker==none {3} else {counter(page).at(marker.location()).first()}
    let n=counter(page).get().first() - first + 1
    place(top+left,dx:286.5pt,dy:771pt,
      text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,str(n)))
  }
  set page(paper:"a4",margin:(left:63pt,right:65.08pt,top:84.8pt,bottom:85.9pt),background:folio)
  place(top+left,[#metadata(none)<ntu-narrative-start>])
  let s(k)=slots.at(k,default:[])
  let section(w,h,label,hint,data,major:false)=context {
    let filled=measure(block(width:w - 11pt,data)).height > .1pt
    let contents={
      block(above:0pt,below:if major {27pt} else {6pt},sticky:true,
        text(font:black,weight:if major {"bold"} else {"regular"},label))
      if hint!=[] {block(above:0pt,below:6pt,sticky:filled,text(font:black,hint))}
      if filled {data}
    }
    let overflow=filled and measure(block(width:w - 11pt,contents)).height + 25.7pt > h
    block(width:w,height:if overflow {auto} else {h},breakable:overflow,
      stroke:.7pt,above:0pt,below:0pt,inset:(left:5.5pt,right:5.5pt,top:18.7pt,bottom:7pt),contents)
  }
  section(467.2pt,300.4pt,"一、选题依据",
    if professional {[课题的研究意义、应用价值、专业领域研究现状及发展动态分析（含主要参考文献）]}
    else {[课题的研究意义、国内外研究现状及发展动态分析（含主要参考文献）]},
    {s("body"); if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(s("bibliography"))}},major:true)
  section(467.2pt,370.5pt,"二、研究方案",[（一）研究目标，研究内容，以及拟解决的关键问题],s("objectives"),major:true)
  pagebreak(weak:true)
  section(462.3pt,341.1pt,"（二）拟采取的研究方案和可行性分析",[],s("method"))
  section(462.3pt,314.1pt,"（三）特点与创新之处",[],s("innovation"))
  pagebreak(weak:true)
  section(459pt,338.7pt,
    if professional {[（四）研究的进度安排、预期论文形式（论文形式包括：专题研究类论文、调研报告、案例分析报告、产品设计/作品创作、方案设计等）]}
    else {[（四）研究的进度安排、预期成果]},[],s("schedule"))
  section(459pt,317.4pt,"三、研究基础",[与本课题相关的前期研究成果，相关课题组或合作团队对本课题的支撑等],s("foundation"),major:true)
}
