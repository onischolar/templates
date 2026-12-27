#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let fang=latin-serif.slice(0,2)+zh-fangsong
  let song=latin-serif.slice(0,2)+zh-serif
  let kai=latin-serif.slice(0,2)+zh-kai
  set document(title:meta.at("title",default:""),author:())
  set page(paper:"a4",margin:(left:48.6pt,right:52.23pt,top:72pt,bottom:72pt),header:none,footer:none)
  set text(font:fang,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:3.6pt,spacing:3.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let head(t,size:9pt,face:fang,strong:true,h:22pt,x:5.5pt)=block(width:494.45pt,height:h,above:0pt,below:0pt,sticky:true,inset:(left:x,top:4.75pt),
    text(t,font:face,size:size,top-edge:size,bottom-edge:0pt,weight:if strong {"bold"}else{"regular"},stroke:if strong {.12pt}else{none}))
  let row(t,c,space:19.2pt)=[
    #block(above:0pt,below:0pt,sticky:true,t)
    #context {if measure(c,width:487.45pt).height > .1pt {v(3.6pt)}}#c
    #if space>0pt {v(space)}
  ]
  let panel(c,h,wide:false,top-space:18.7pt)=pad(left:if wide {0pt}else{4pt},block(width:if wide {494.45pt}else{490.45pt},breakable:true,stroke:1.5pt,above:0pt,below:0pt,inset:(left:if wide {5.5pt}else{1.5pt},right:3pt,top:top-space,bottom:5pt),[
    #c
    #context {let mh=measure(c,width:if wide {485.95pt}else{485.95pt}).height;let min=h - top-space - 5pt;if mh < min {v(min - mh,weak:false)}}
  ]))
  head([二、立项依据])
  panel([
    #row([  1、课题研究目的、意义及应用前景],s("purpose"))
    #row([  2、国内外最新研究概况、水平和发展趋势],s("rationale"))
    #row([  3、主要参考文献],if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(s("bibliography"))}else{[]},space:0pt)
  ],657.55pt)
  pagebreak(weak:true)
  head([三、研究方案])
  panel([
    #row([  1、研究内容],s("body"))
    #row([  2、预期研究目标和考核指标],s("goals"))
    #row([  3、需解决的关键问题和技术难点],s("challenges"))
    #row([  4、拟采取的研究方法和技术路线（须具体翔实，包括理论分析、计算、实验方法、实验步骤等）],s("research-method"))
    #row([  5、申请项目的特色或创新之处],s("innovation"))
    #row([  6、可能遇到的问题及解决对策],s("risk-response"))
    #row([  7、成果形式（包括提交、发表论文的数量及时限或专利申请或授权数量）],s("outcomes"),space:0pt)
  ],649pt)
  pagebreak(weak:true)
  head([四、研究计划],size:14pt)
  panel([
    #row([1、研究进度计划及阶段目标],s("schedule"))
    #row([  2、拟在全重实验室从事研究工作的安排（包括需使用的全重实验室仪器设备的品种、数量、使用时数及使用时间安排，试验、测试次数等）],s("laboratory-plan"),space:0pt)
  ],649pt)
  pagebreak(weak:true)
  head([五、已具备的研究条件],size:10.5pt,face:song,strong:false,x:8.4pt)
  panel(row([申请者与本课题有关的研究工作基础和工作积累],s("research-basis"),space:0pt),294.6pt,wide:true)
  head([六、申请者与本全重实验室现有研究课题的联系、合作情况],size:10.5pt,face:song,strong:false,h:35.7pt,x:0pt)
  panel({
    set text(font:kai,size:14pt,top-edge:14pt,bottom-edge:0pt)
    set par(leading:5.6pt,spacing:5.6pt)
    s("cooperation")
  },334.7pt,top-space:6pt)
}
