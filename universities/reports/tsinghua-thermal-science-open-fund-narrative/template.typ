#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let blind=meta.at("is_blind",default:false)
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(left:62.35pt,right:56.7pt,top:72.3pt,bottom:72pt),
    background:{
      place(top+left,dx:62.35pt,dy:44.3pt,block(width:476.2pt,align(center,text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,[清华大学热科学与动力工程教育部重点实验室开放基金项目课题申请书]))))
      place(top+left,dx:62.35pt,dy:60.5pt,line(length:476.2pt,stroke:.5pt))
    },footer:context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1"))),footer-descent:35%)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let title(t)=text(font:zh-sans,size:14pt,weight:"bold",top-edge:14pt,t)
  let lab(t)=text(font:latin-serif.slice(0,2)+zh-sans,size:12pt,weight:"bold",top-edge:12pt,t)
  let frame(x,w,h,content)=context {
    let natural=measure(block(width:w - 11.4pt,content)).height+20pt
    pad(left:x - 62.35pt,block(width:w,height:if natural>h {auto}else{h},
      above:0pt,below:0pt,breakable:natural>h,stroke:.5pt,inset:(x:5.7pt,top:13pt,bottom:7pt),content))
  }
  let fld(t,k,refs:false)={
    let v=s(k)
    let bib=s("bibliography")
    block(sticky:has(v) or (refs and has(bib)),above:0pt,below:12pt,lab(t))
    if has(v) {
      if k in ("significance","research-foundation","progress") {
        set text(font:latin-serif.slice(0,2)+zh-sans,size:12pt,weight:"bold",top-edge:12pt)
        set par(leading:if k=="progress" {6pt}else{3.6pt},spacing:if k=="progress" {6pt}else{9.6pt})
        v
      } else {
        let sz=if k=="body" {10.5pt}else{12pt}
        set text(font:zh-fangsong,size:sz,top-edge:sz,weight:"regular")
        set par(leading:15.6pt - sz,spacing:21.6pt - sz)
        v
      }
    }
    if refs and has(bib) {render-bib(bib)}
  }
  v(10pt)
  block(sticky:true,above:0pt,below:17.4pt,title([三、立项依据与研究内容]))
  frame(59.5pt,487.5pt,646.3pt,fld([1．项目的立项依据（研究意义、国内外研究现状及发展动态分析。）],"significance",refs:true))
  pagebreak(weak:true)
  frame(54pt,487.5pt,653.7pt,fld([2．项目的研究内容、研究目标，以及拟解决的关键科学问题。],"body"))
  pagebreak(weak:true)
  frame(53.5pt,494pt,685.7pt,fld([3．研究方案及可行性分析。（包括研究方法、技术路线、实验方案、关键技术等说明）],"methods"))
  pagebreak(weak:true)
  frame(53.5pt,494pt,80.9pt,fld([4. 项目特色与创新点。],"innovation"))
  pagebreak(weak:true)
  v(10pt)
  block(sticky:true,above:0pt,below:17.4pt,title([四、研究基础与工作条件]))
  frame(56.8pt,487.4pt,646.3pt,{
    let first=fld([1．工作基础与工作条件],"research-foundation")
    context {
      let nh=measure(block(width:476pt,first)).height
      block(height:if nh>186pt {auto}else{186pt},breakable:nh>186pt,above:0pt,below:0pt,first)
    }
    block(sticky:has(s("applicant-background")),above:0pt,below:12pt,lab([2．申请人简介]))
    if not blind and has(s("applicant-background")) {text(font:zh-fangsong,size:12pt,weight:"regular",s("applicant-background"))}
  })
  pagebreak(weak:true)
  v(10pt)
  block(sticky:true,above:0pt,below:17.4pt,title([五、项目进度计划及预期研究成果]))
  frame(56.8pt,487.4pt,646.3pt,{
    let progress=fld([（包括年度进度安排、阶段性成果、考核指标等）],"progress")
    context {
      let h=measure(block(width:476pt,progress)).height
      block(height:if h>462.1pt {auto}else{462.1pt},breakable:h>462.1pt,above:0pt,below:0pt,progress)
    }
    block(above:0pt,below:0pt,{
      set text(font:zh-sans,size:12pt,top-edge:12pt)
      set par(justify:false,leading:6pt,spacing:6pt)
      block(height:47pt,above:0pt,below:0pt,[#text(fill:rgb("#ff0000"),weight:"bold")[成果标注]研究成果（包括论文、专著、技术文件、专利等）要进行标注，且注明项目依托])
      block(height:47pt,above:0pt,below:0pt,[重点实验室，没有标注的，课题结题验收时不予承认是本课题的研究成果。#text(size:14pt,weight:"bold",fill:rgb("#ff0000"))[中英文标注]])
      block(height:47pt,above:0pt,below:0pt,[#text(size:14pt,weight:"bold",fill:rgb("#ff0000"))[为“热科学与动力工程教育部重点实验室”] #text(font:latin-serif,size:14pt,weight:"bold",fill:rgb("#ff0000"))[( Key Laboratory of Thermal ]])
      block(above:0pt,below:0pt,[#text(font:latin-serif,size:14pt,weight:"bold",fill:rgb("#ff0000"))[Science and Power Engineering of Ministry of Education)] #text(size:15pt,fill:rgb("#444444"))[。]])
    })
  })
}
