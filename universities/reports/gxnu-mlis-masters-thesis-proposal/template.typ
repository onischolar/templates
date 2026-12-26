#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let blind=meta.at("is_blind",default:false)
  let priv(k)=if blind {""}else{m(k)}
  let names=if blind {()}else{meta.at("authors",default:()).map(a=>a.name)}
  let bs=if m("body_size")=="five" {10.5pt}else{12pt}
  let pitch=if m("body_size")=="five" {20pt}else{22pt}
  let serif=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  set document(title:m("title"),author:names)
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:90pt,right:90pt),header:none,footer:none)
  set text(font:serif,lang:"zh",size:bs,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:pitch - bs,spacing:pitch - bs,first-line-indent:(amount:2em,all:true),justify:false)
  set heading(numbering:none)
  show heading: h=>block(above:if h.level==1{pitch/2}else{pitch - bs},below:pitch - bs,sticky:true,inset:(left:2em),text(font:if h.level>=5{serif}else{hei},size:bs,weight:if h.level==4{"regular"}else{"bold"},h.body))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let underline-field(t,w)=block(width:w,above:0pt,below:0pt,stroke:(bottom:.6pt),inset:(bottom:2pt),t)
  {
    set text(size:14pt,font:serif,top-edge:14pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    v(9.3pt);block(above:0pt,below:0pt,text(weight:"bold")[附件3：])
    v(16.4pt)
    block(width:100%,above:0pt,below:0pt,align(center,text(font:hei,size:16pt,weight:"bold")[广西师范大学研究生学位论文选题报告登记表]))
    v(10.5pt)
    grid(columns:(84pt,175pt,42pt,1fr),gutter:0pt,[学院（部）：],underline-field(priv("school"),175pt),[学号：],underline-field(priv("student_id"),114.3pt))
    v(6pt)
    grid(columns:(42pt,105pt,126pt,1fr),gutter:0pt,[姓名：],underline-field(names.join("、"),105pt),[导师姓名、职称：],underline-field(priv("supervisor"),142.3pt))
    v(6pt)
    grid(columns:(98pt,1fr),gutter:0pt,[学科（领域）：],underline-field([　图书情报],317.3pt))
    v(6pt)
    grid(columns:(70pt,1fr),gutter:0pt,[研究方向：],underline-field(m("research_direction"),345.3pt))
    v(6pt)
    grid(columns:(70pt,1fr),gutter:0pt,[论文题目：],underline-field(m("title"),345.3pt))
    v(9pt)
  }
  let title(t)=block(sticky:false,above:pitch/2,below:pitch - bs,inset:(left:2em),text(font:hei,size:bs,weight:"bold",t))
  let sub(t,c,min:0pt,strong:true)=[
    #block(sticky:c!=[],above:0pt,below:pitch - bs,inset:(left:2em),text(font:hei,weight:if strong{"bold"}else{"regular"},t))
    #c
    #if c==[] {v(min)}
  ]
  let content=[
    #title([一、学位论文选题的来源、研究的目的及意义（包括在我国应用的前景）、国内外研究现状及水平。])
    #sub([（一）选题来源],s("topic-source"),min:33pt)
    #sub([（二）研究目的],s("purpose"),min:33pt)
    #sub([（三）研究意义],s("significance"))
    #sub([1.理论意义],s("theoretical-significance"),min:18pt)
    #sub([2.实践意义],s("practical-significance"),min:18pt)
    #sub([（四）国内外研究现状],s("previous-research"),min:33pt)
    #block(sticky:false,above:pitch - bs,below:pitch - bs,inset:(left:2em),text(weight:"bold")[参考文献：])
    #if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(s("bibliography"))}else{v(22pt)}
    #title([二、学位论文研究的主要内容、方案和准备采取的措施。])
    #sub([（一）研究内容],[#s("body")])
    #sub([1.研究框架],s("research-framework"),min:18pt)
    #sub([2.研究思路],s("research-approach"),min:33pt)
    #sub([3.研究方法],s("research-method"),min:33pt)
    #sub([论文大纲],s("outline"),min:33pt)
    #sub([（二）研究方案],s("research-plan"),min:18pt)
    #sub([（三）研究措施],s("measures"),min:18pt)
    #title([三、已进行的科研工作基础和已具备的科学研究条件（包括到什么地方调查研究，在哪个实验室进行试验，主要的仪器设备），对其他单位的协作要求，指导及辅导试验，论文撰写的合作人员。])
    #sub([（一）已进行的科研工作基础],s("research-basis"),min:18pt)
    #sub([（二）已具备的科学研究条件],s("conditions"),min:33pt)
    #sub([（三）对其他单位的协作要求（按实际需要）],s("cooperation"),min:33pt)
    #title([四、学位论文总工作量，文献阅读，科学调查，试验阶段，理论分析，论文初稿，文字总结各阶段的进度（起讫日期）和要求，预期结果。])
    #sub([（一）学位论文总工作量],s("workload"),min:18pt)
    #sub([（二）论文进度安排],s("schedule"),min:33pt)
    #sub([（三）预期结果],s("outcomes"),min:33pt)
    #title([五、备注])
    #s("notes")
    #if s("notes")==[] {v(18pt)}
  ]
  pad(left:-3.3pt,right:-31.4pt,block(width:450pt,stroke:.5pt,inset:(x:2.45pt,y:4pt),breakable:true,above:0pt,below:0pt,{set align(left+top);content}))
  v(18pt)
  text(size:10.5pt)[注：上述栏目可另加附页。]
  if not blind {
    v(55pt)
    let reviewer(t,c,sig,h)=table.cell(align:left+top,breakable:c!=[],[
      #title(t)
      #c
      #if c==[] {v(h - 46pt)}
      #align(right,sig)
    ])
    pad(left:-3.3pt,right:-31.4pt,table(columns:(450pt,),stroke:.5pt,inset:(x:2.45pt,y:4pt),
      reviewer([六、导师意见：],s("supervisor-review"),[导师（签名）：　　　　　　],217.5pt),
      reviewer([七、考核（评审）小组意见：],s("committee-review"),[考核（评审）小组组长（签名）：　　　　　　],155.1pt),
      reviewer([八、学院（部）意见：],s("department-review"),[学院（部）负责人（签名）：　　　\ 学院（部）（公章）　　　\ 年　月　日],217.5pt),
      reviewer([九、学校审批意见：],s("school-review"),[研究生院（公章）　　　　　　\ 年　月　日],201.9pt)))
  }
}
