#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ],"")
  set document(title:meta.at("title",default:""),author:())
  set heading(numbering:"1.1")
  show heading: set block(above:7.5pt,below:7.5pt,sticky:true)
  set table(align:left+top,inset:4pt)
  show figure.caption: set block(width:100%,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set page(paper:"a4",margin:(left:54pt,right:73pt,top:38pt,bottom:40pt))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:3pt,spacing:3pt,justify:true)
  show heading: set text(size:10.5pt,weight:"bold")
  let frame(c,h)=if c in (none,[],[ ]) {
    block(width:100%,height:h,stroke:.6pt,inset:4pt)
  }else{
    block(width:100%,stroke:.6pt,inset:4pt,breakable:true,c)
  }
  let field(t,n)=block(width:100%,sticky:true,above:0pt,below:6pt,[#strong(t)#n])
  field([二、本研究项目的科学依据和意义],[（包括科学意义和应用前景，国内外研究概况、水平和发展趋势，学术思想，立论根据，特色或创新之处，主要参考文献目录和出处，限10000字内。）])
  frame({s("rationale");if has("bibliography") or has("bib_manual") or slots.at("bib_entries",default:()).len()>0{render-bib(s("bibliography"),size:10.5pt,leading:3pt,entry-spacing:5pt)}},177pt)
  pagebreak()
  field([三、内容与方法],[])
  v(8pt)
  field([1、研究内容和预期成果],[（研究项目的具体内容和重点解决的科学问题，预期成果和提供的形式。如系理论成果，应写明在理论上解决哪些问题；如系应用性成果，应写明其应用前景，限5000字内。）])
  frame(s("body"),153pt)
  pagebreak()
  field([2、拟采取的研究方法和技术路线],[（包括研究工作的总体安排和进度，理论分析、计算、实验方法和步骤可能遇到的问题和解决办法，限3000字内。）])
  frame(s("methods"),214pt)
  pagebreak()
  field([四、进度安排],[（进度安排每一项的结束日期和开始日期必须衔接起来。）])
  if has("schedule"){s("schedule")}else{
    table(columns:(60pt,65pt,65pt,1fr),align:left+top,stroke:.5pt,
      table.header([排序号],[开始日期],[结束日期],[主要工作内容（研发进度）（500字内）]),
      ..range(8).map(i=>(table.cell(v(13pt)),[],[],[])).flatten())
  }
  pagebreak()
  field([五、现有研发基础和已具备条件],[（包括过去的研究工作基础，现有的主要仪器设备、研究技术人员及协作条件，限3000字内。）])
  frame(s("foundation"),187pt)
  pagebreak()
  field([六、申请者和主要成员业务简历],[（逐个填写主要学历和研究工作简历，近期发表的与本项目有关的主要论著目录和科研成果名称，并注明出处及获奖情况。如承担过科学基金资助项目，应写清楚完成情况和国内外评价、引用及应用情况，限5000字内。）])
  frame(s("applicant-cv"),192pt)
}
