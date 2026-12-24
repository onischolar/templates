#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let people=if named {meta.authors.map(a=>a.name)}else {()}
  let use(k,priv:false)={
    let v=meta.at(k,default:none)
    if v==none or (priv and not named) {""}else {str(v)}
  }
  let st=use("folio_first")
  let start=if st.match(regex("^[1-9][0-9]{0,4}$"))!=none {int(st)}else {1}
  let face=zh-fangsong
  set document(title:meta.title,author:people)
  set page(paper:"a4",flipped:true,margin:(top:53pt,bottom:61pt,left:54.95pt,right:47.85pt),header:none,footer:context align(center,move(dx:-6.15pt,dy:-3.15pt,text(size:12pt,"- "+str(here().page() + start - 1)+" -"))),footer-descent:1%)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(leading:4.5pt,spacing:4.5pt,justify:true)
  set heading(numbering:"1.1")
  set math.equation(numbering:"(1)")
  align(left,block(inset:(left:37.2pt),text(font:zh-sans,size:16pt,top-edge:16pt,[附件2：])))
  v(1pt)
  align(center,text(font:zh-serif,size:18pt,weight:"bold",top-edge:18pt,[信息工程学院教学资源检查评价表]))
  v(7pt)
  let field(k,value)=text(size:12pt,top-edge:12pt,[#k#value])
  let fields=(
    field("学院：",use("college")),field("教师：",people.join("、")),field("所在教研室：",use("division",priv:true)),
    field("课程名称：",use("course")),field("检查人签名：",""),field("日期：",use("date",priv:true)))
  block(inset:(left:37.2pt),layout(size=>{
    let original=(99pt,81.85pt,134.4pt,151.7pt,128.6pt)
    let blank=people.len()==0 and ("college","division","course","date").all(k=>use(k)=="")
    let needed=fields.map(x=>measure(x).width+4pt)
    let remainder=size.width - needed.sum()
    let columns=if blank {
      (..original,1fr)
    }else if remainder>=0pt {
      needed.map(w=>w+remainder/6)
    }else {
      (112pt,76pt,160pt,160pt,84pt,1fr)
    }
    grid(columns:columns,align:top+left,inset:0pt,..fields)
  }))
  v(1.5pt)
  let scores=range(1,5).map(j=>use("score_"+str(j)))
  let maxima=(30,35,10,25)
  let all-numeric=scores.enumerate().all(((i,s))=>s.match(regex("^[0-9]{1,2}(\\.[0-9]{1,3})?$"))!=none and float(s)<=maxima.at(i))
  let num(x)=align(center,x)
  let p(x)=par(first-line-indent:(amount:21pt,all:true),x)
  let red(x)=text(fill:rgb("#ee2424"),x)
  let cell(x)=block(width:100%,above:0pt,below:0pt,x)
  let row(n,label,main,rules)=(
    num(str(n)),num(label),table.cell(align:left+horizon,inset:(x:5.4pt,top:1pt,bottom:6pt),block(width:100%,inset:0pt,cell(main))),
    table.cell(align:left+horizon,inset:(x:5.4pt,top:1pt,bottom:6pt),cell(rules)),num(str(maxima.at(n - 1))),
    num(scores.at(n - 1)),use("remark_"+str(n),priv:true))
  let min-height(h,c)=layout(size=>block(width:size.width,height:calc.max(h - 7pt,measure(block(width:size.width,c)).height),align(horizon,c)))
  let header(..items)=table.header(..items.pos().map(item=>min-height(30.5pt,align(center,strong(item)))))
  table(columns:(35.6pt,74.3pt,281.7pt,206.9pt,30pt,30pt,80.6pt),align:center+horizon,inset:(x:3pt,top:1pt,bottom:6pt),stroke:0.48pt,
    header([序号],[评价指标],[主要检测点],[评分细则],[分#linebreak()值],[得#linebreak()分],[备注]),
    ..row(1,"整体设计",
      min-height(60.5pt,p([包含整体的教学内容、学情分析、教学目标、重点难点、教学策略），详略得当，教学方法与手段得当，教学目标明确、全面，教学内容设计具有系统性，教学方法合适且有创新性。])),
      p([每缺1项，扣6分，扣完为止；整体进行综合评价（针对内容丰富度、是否规范、创新性、可推广性等方面进行综合评价）。])),
    ..row(2,"单元设计",
      min-height(120.5pt,[
        #p([授课信息、内容分析、学情分析、教学目标、教学策略、教学活动安排、课后反思等教学基本要素是否齐全，教学设计合理、重难点突出、详略得当（课中教学活动安排应占主要篇幅），体现原创性、#red[创新性（如有效融入 AI 教学技术）]，教学环节及时间分配合理；对教学效果、特色创新、教学诊改进行针对性教学反思，不能通篇雷同。])
        #p([原则上以2学时为一个单元设计，专周实习实训、以及有场地设备特殊要求的实训教学内容可连续安排3–4学时。])
      ]),
      [根据每个单元设计内容丰富程度、是否完整、是否包含所有教学基本要素、表述是否规范、是否雷同等，进行综合评价。（若与其他老师雷同，该项评分不超过15分）]),
    ..row(3,"多媒体课件",
      min-height(60.5pt,p([课件是否原创，内容是否符合高职学生的认识基础和规律，图文并茂，便于学生阅读和理解。内容与单元设计是否一致；课件是否及时补充新知识，根据行业发展及时更新内容；#red[课件是否有效融入 AI 元素]。])),
      [是否原创、设计的美观度、内容的丰富度、与单元设计的匹配程度，进行综合评分。（若为教材配套课件且无原创，课件形式不拘泥于 PPT，该项评分不超过4分）]),
    ..row(4,"线上教学资源",
      min-height(105.5pt,p([能够结合学习通等线上平台教学，包括作业布置、签到、课堂互动等，每学分2次作业，能按规定及时批改；以及学习通、学银在线等线上平台课外互动次数不低于5次，建有教学视频、课程题库且使用率高等。是否原创，课程教学视频、课程资料等资源数量和类型的丰富程度等。])),
      p([无布置无批改，每缺1次扣2分，有布置无批改，每缺1次扣1分，扣完为止，无互动，缺1次扣1分。无题库则扣5分，有自建题库但未使用扣2分，有建了平台、有题库但未使用扣4分，无教学视频扣5分。（线上资源更新时间超过3年扣3分，超过5年扣5分）])),
    table.cell(colspan:4,breakable:false,min-height(15.5pt,[合计])),[100],
    if all-numeric {str(calc.round(scores.map(float).sum(),digits:3))}else {""},[]
  )
  let b=slots.at("body",default:none)
  let ap=slots.at("appendix",default:none)
  let bib=slots.at("bibliography",default:none)
  if b!=none or ap!=none or bib not in (none,[]) {
    set page(margin:(top:53pt,bottom:85pt,left:54.95pt,right:47.85pt),footer-descent:30%)
    set text(font:(..latin-serif,..zh-serif).dedup(),size:12pt,top-edge:12pt)
    set par(leading:6pt,spacing:6pt,first-line-indent:24pt)
    b
    if bib not in (none,[]) {bib}
    ap
  }
}
