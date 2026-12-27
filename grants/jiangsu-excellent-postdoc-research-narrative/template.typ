#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let val(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(c)=c not in ("",[],[ ],none)
  let blind=val("is_blind")==true
  set document(title:if has(val("project_title")) {val("project_title")} else {val("title")},author:())
  set page(paper:"a4",margin:(left:70.35pt,right:70.35pt,top:102.77pt,bottom:112.58pt))
  set text(font:zh-serif,size:9pt,lang:"zh",top-edge:9pt,bottom-edge:0pt,overhang:false)
  set par(leading:6.96pt,spacing:6.96pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show std.heading: set text(size:9pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let fwidth=454.6pt
  let ink=latin-serif.slice(0,2)+zh-sans
  let divide=move(dx:-4.65pt,line(length:453.16pt,stroke:.72pt))
  let numbered(num,t,cont:none,foundation:false)={
    pad(left:9pt,block(above:0pt,below:0pt,[#text(font:latin-serif,weight:if num==1 and not foundation { "regular" } else { "bold" })[#str(num).]#h(2.3pt)#t]))
    if cont!=none {block(above:if foundation {13.08pt} else {6.96pt},below:0pt,cont)}
  }
  let divider-title(h0,c)={
    block(above:0pt,below:.42pt,divide)
    pad(left:6pt,block(above:0pt,below:3pt,sticky:true,[
      #text(size:12pt,top-edge:12pt)[#h0]#text(font:ink,size:12pt,top-edge:12pt)[（限 #c 字以内）]
    ]))
    block(above:0pt,below:0pt,divide)
  }
  let g1=(
    (1,[#text(weight:"bold")[项目的立项依据]（研究意义、国内外研究现状及发展动态分析，需结合科学研究发展趋势来论述科学意义；],[或结合国民经济和社会发展中迫切需要解决的关键科技问题来论述其应用前景。附主要参考文献目录）；],"body",35.28pt),
    (2,[#text(weight:"bold")[项目的研究内容、研究目标，以及拟解决的关键科学问题或技术难点]（此部分为重点阐述内容）；],none,"research-content",309.24pt),
  )
  let g2=(
    (3,[#text(weight:"bold")[拟采取的研究方案及可行性分析]（包括研究方法、技术路线、实验手段、关键技术等说明）；],none,"research-method",13.56pt),
    (4,[#text(weight:"bold")[本项目的特色与创新之处；]],none,"innovation",205.56pt),
    (5,[#text(weight:"bold")[年度研究计划及预期研究结果]],none,"timeline",419.52pt),
  )
  let g3=(
    (1,[#text(weight:"bold")[研究基础]（与本项目相关的研究工作积累和已取得的研究工作成绩）；],none,"foundation",40.08pt),
    (2,[#text(weight:"bold")[工作条件]（包括已具备的实验条件，尚缺少的实验条件和拟解决的途径，包括利用国家实验室、国家重点实],[验室和部门重点实验室等研究基地的计划与落实情况）；],"work-conditions",139.2pt),
    (3,[#text(weight:"bold")[正在承担的与本项目相关的科研项目情况]],none,"related-projects",271.2pt),
  )
  let field(k)={if not (blind and k=="related-projects") {s(k)}}
  let populated(group)=group.any(t=>has(field(t.at(3)))) or (group==g1 and (slots.at("bibliography", default: none) not in (none, [], [ ])))
  let positioned(y,c)=place(top+left,dy:y - 9pt,block(width:100%,above:0pt,below:0pt,c))
  let frame(m,c,grow:false)=context {
    let h=measure(block(width:fwidth - 10.74pt,above:0pt,below:0pt,c)).height
    let spills=grow and h > m - 2pt
    block(width:fwidth,height:if spills {auto} else {m},breakable:spills,above:0pt,below:0pt,
      inset:(left:5.37pt,right:5.37pt,top:0pt,bottom:if spills {5pt} else {0pt}),stroke:1.44pt,c)
  }
  let blocks(group,end-y)={
    for (i,(n,t,cont,k,y)) in group.enumerate() {
      let c={
        block(above:0pt,below:7pt,sticky:true,numbered(n,t,cont:cont,foundation:group==g3))
        if has(field(k)) {block(above:0pt,below:12pt,field(k))}
        if k=="body" and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
          block(above:4pt,below:5pt,sticky:true)[主要参考文献]
          render-bib(s("bibliography"))
        }
      }
      let goal=(if i+1==group.len() {end-y} else {group.at(i+1).at(4)}) - y
      context {
        let h=measure(block(width:fwidth - 10.74pt,above:0pt,below:0pt,c)).height
        if h <= goal {
          block(width:100%,height:goal,above:0pt,below:0pt,breakable:false,c)
        } else {c;v(7pt)}
      }
    }
  }
  let fixed-title(y,c,head0)={
    place(top+left,dx:6pt,dy:y - 12pt,block(width:100%,above:0pt,below:0pt,[
      #text(size:12pt,top-edge:12pt)[#head0]#text(font:ink,size:12pt,top-edge:12pt)[（限 #c 字以内）]
    ]))
  }
  let fixed-line(y)=place(top+left,dx:-4.65pt,dy:y,line(length:453.16pt,stroke:.72pt))
  let first=populated(g1)
  frame(613.05pt,{
    fixed-title(12.84pt,6000,[（三）立项依据与研究内容])
    fixed-line(22.04pt)
    if first {v(26.28pt);blocks(g1,608pt)}
    else {for (n,t,cont,_,y) in g1 {positioned(y,numbered(n,t,cont:cont))};v(1pt)}
  },grow:first)
  pagebreak(weak:true)
  let second=populated(g2)
  frame(626.55pt,{
    if second {v(4.56pt);blocks(g2,621pt)}
    else {for (n,t,cont,_,y) in g2 {positioned(y,numbered(n,t,cont:cont))};v(1pt)}
  },grow:second)
  pagebreak(weak:true)
  let third=populated(g3) or has(s("other"))
  frame(624.95pt,{
    fixed-title(12.84pt,1000,[（四）研究基础与工作条件])
    fixed-line(22.04pt)
    if third {
      v(31.08pt)
      blocks(g3,426.54pt)
      divider-title([（五）其他需要说明的情况],1000)
      v(7pt);s("other");v(10pt)
    } else {
      for (n,t,cont,_,y) in g3 {positioned(y,numbered(n,t,cont:cont,foundation:true))}
      fixed-line(417.54pt)
      fixed-title(429.96pt,1000,[（五）其他需要说明的情况])
      fixed-line(433.34pt)
      v(1pt)
    }
  },grow:third)
}
