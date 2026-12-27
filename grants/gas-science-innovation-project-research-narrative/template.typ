#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:[])
  let has(v)=v!=none and v!="" and v!=[] and v!=[ ]
  let blind=meta.at("is_blind",default:false)
  let auth=if blind {()} else {meta.at("authors",default:())}
  let masked=("lead-institution","participating-institutions","lead-achievements","division-of-work","previous-work")
  let get(k)=if blind and k in masked {[]} else {s(k)}
  let (f,kai,hei)=(zh-fangsong,zh-kai,zh-sans)
  let foot=context {
    let n=counter(page).get().first()
    align(right,text(font:f,size:9pt,[— #n —]))
  }
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(x:70.9pt,top:72.9pt,bottom:76pt),footer-descent:11%,footer:foot)
  set text(font:f,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:(amount:24pt,all:true),leading:16.45pt,spacing:16.45pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,font:hei,weight:"bold")
  show heading:set block(sticky:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let step=text.size+par.leading
    if it.placement==none {block(above:step,below:step,it)}
    else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
  }
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  let hd(t,level:1)=block(sticky:true,width:100%,above:0pt,below:24.6pt,{
    set par(first-line-indent:0pt)
    text(t,font:if level==1 {hei} else {kai})
  })
  let desc(k,p)={
    let v=get(k)
    block(width:100%,above:0pt,below:21.1pt,sticky:has(v),{
      set text(size:12pt,top-edge:12pt)
      set par(leading:21.1pt)
      p
    })
    if has(v) {block(width:100%,above:0pt,below:16.45pt,v)}
  }
  let row(t,k,p)={hd(t,level:2);desc(k,p)}
  hd([一、立项依据])
  row([（一）项目背景],"background",[（限 1000 字以内。）])
  row([（二）国内外现状和发展趋势],"state-of-art",[（限 2000 字以内。）])
  row([（三）拟解决的主要问题],"research-problem",[（限 1000 字以内。）])
  hd([二、项目研究和服务保障主要内容、目标及考核指标])
  row([（一）主要研究和服务保障内容],"body",[（针对拟解决的主要问题计划开展的主要研究和服务保障工作内容、实施路径等，及项目与所属指南方向的匹配性等。限 3000 字以内。）])
  row([（二）项目拟采取的研究方法],"methods",[（针对项目研究拟解决的主要问题，拟采用的方法、原理、机理、算法、模型等，及可行性、先进性分析等。限 2000 字以内。）])
  row([（三）项目目标、预期成果与考核指标],"targets-summary",[（限 2000 字以内，并填写附表 1“项目目标、预期成果与考核指标表”。）])
  row([（四）项目预期成果的呈现形式及描述],"result-format",[（限 1000 字以内。）])
  row([（五）预期经济社会效益],"impact",[（项目的科学、技术、产业预期指标及科学价值、社会、经济、生态效益等。限 1000 字以内。）])
  row([（六）主要创新点],"innovation",[（围绕基础前沿、共性关键技术或应用示范等层面，简述项目的主要创新点。每项创新点的描述限 500 字以内。）])
  pagebreak(weak:true)
  hd([三、进度安排])
  desc("schedule",[（包括项目主要研究任务的研发进度、年度安排、中期目标等。限 2000 字以内。）])
  hd([四、实施条件])
  row([（一）牵头申报单位情况],"lead-institution",[（包括牵头单位简介、运行管理制度、科研能力与条件等。限 800 字以内。）])
  row([（二）参与单位情况],"participating-institutions",[（包括参与单位简介、选择原因及其优势、在本项目中承担的工作任务等。限 600 字以内。）])
  row([（三）项目负责人的科研水平及主要成果],"lead-achievements",[（限 600 字以内。）])
  row([（四）前期工作基础],"previous-work",[（限 600 字以内。）])
  hd([五、项目组织实施、保障措施及风险分析])
  row([（一）项目任务分工],"division-of-work",[（项目参与单位承担的主要任务。限 1000 字以内。）])
  row([（二）项目组织实施机制],"mechanism",[（包括项目内部组织管理方式、协调机制等。限 1000 字以内。）])
  row([（三）保障措施],"support",[（项目实施的政策、组织和资源支撑条件。限 1000 字以内。）])
  row([（四）知识产权对策、成果管理及合作权益分配],"ip",[（限 1000 字以内。）])
  row([（五）风险分析及对策],"risks",[（从技术风险、市场风险、政策风险等几个方面分析项目实施可能面临的风险并提出对策。限 1000 字以内。）])
  hd([六、项目团队])
  desc("none",[（填报附表 2“项目组成员基本情况表”。）])
  let refs=s("bibliography")
  if has(refs) {
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    render-bib(refs)
  }
  set page(paper:"a4",flipped:true,margin:(x:72pt,top:95.6pt,bottom:66pt),footer-descent:6%,footer:foot)
  set text(font:f,size:10.4pt,top-edge:10.4pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:9.6pt,spacing:9.6pt,justify:false)
  let top(num,t)={
    block(width:100%,height:24.1pt,sticky:true,above:0pt,below:0pt,text(size:12pt,[附表#num：]))
    block(width:100%,height:18.5pt,sticky:true,above:0pt,below:0pt,align(center,text(size:12pt,t)))
  }
  let val(r,k)=str(r.at(k,default:""))
  top(1,[项目目标、预期成果与考核指标表])
  let rows=meta.at("assessment_rows",default:())
  let examples=(
    table.cell(rowspan:6,[]),table.cell(rowspan:2,[1：]),[指标1.1],[],[],[],[],[],
    [……],[],[],[],[],[],
    table.cell(rowspan:2,[2：]),[指标2.1],[],[],[],[],[],
    [……],[],[],[],[],[],
    table.cell(rowspan:2,[…]),[指标],[],[],[],[],[],
    [……],[],[],[],[],[],
  )
  let entries=if rows.len() > 0 {rows.map(r=>("goal","result","indicator","kind","initial","interim","final","method").map(k=>val(r,k))).flatten()} else {examples}
  let dims=(23.8pt,23.7pt) + (if rows.len()==0 {(38.3pt,19.8pt,19.8pt,19.8pt,19.8pt,19.8pt)} else {()})
  pad(left:8.8pt,right:8.8pt,table(columns:(59.5pt,42.6pt,61.3pt,54.3pt,169.6pt,94.6pt,99.5pt,98.9pt),
    rows:dims,align:center+horizon,stroke:.5pt,inset:(x:2pt,top:2pt,bottom:6pt),
    table.header(table.cell(rowspan:2,[项目目标]),table.cell(rowspan:2,[预期成果名称]),table.cell(colspan:5,[考核指标]),
      table.cell(rowspan:2,[考核方式（方法）及评价手段]),[指标名称],[指标性质],[立项时已有指标值/状态],[中期指标值/状态],[完成时指标值/状态]),
    ..entries))
  let note(t)=block(width:100%,above:6pt,below:0pt,{
    set text(size:9.9pt)
    set par(leading:10.1pt,spacing:10.1pt)
    t
  })
  note([
  备注：

  1.“项目目标”，应从以下方面明确描述：（1）项目研发主要针对什么问题和需求；（2）将要解决哪些科学问题、突破哪些核心/共性/关键技术；（3）预期成果；（4）成果将以何种方式应用在哪些领域/行业/重大工程等，并拟在竞技体育、全民健身、体育产业等方面发挥何种的作用和影响。

  2.“考核指标”，指相应成果的数量指标、技术指标、质量指标、应用指标和产业化指标等，其中，数量指标可以为专利、产品等的数量；论文代表作应注重质量，不以数量作为评价标准；技术指标可以为关键技术、产品的性能参数等；质量指标可以为产品的耐震动、高低温、无故障运行时间等；应用指标可以为成果应用的对象、范围和效果等；产业化指标可以为成果产业化的数量、经济效益等。同时，对各项考核指标需填写立项时已有的指标值/状态以及项目完成时要到达的指标值/状态。同时，考核指标也应包括支撑和服务其他重大科研、经济、社会发展、生态环境、科学普及需求等方面的直接和间接效益。如对国家重大工程、社会民生发展等提供了关键技术支撑，成果转让并带动了环境改善、实现了销售收入等。若某项成果属于开创性的成果，立项时已有指标值/状态可填写“无”，若某项成果在立项时已有指标值/状态难以界定，则可填写“/”。

  3.“考核方式（方法）”，应提出符合相关研究成果与指标的具体考核技术方法、测算方法等。])
  pagebreak(weak:true)
  top(2,[项目组成员基本情况表])
  let roster=range(calc.max(6,auth.len())).map(i=>{
    let a=auth.at(i,default:(:))
    let work=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(x=>x!="").join("；")
    let num=str(i+1)
    let position=if auth.len()==0 {("项目负责人","技术骨干人员","参与人员").at(i,default:"")} else {val(a,"project_role")}
    (num,val(a,"name"),val(a,"gender"),val(a,"birth_date"),val(a,"position"),val(a,"degree"),val(a,"major"),work,
      val(a,"person_months"),val(a,"project_task"),position)
  })
  table(columns:(49.1pt,50.1pt,31.2pt,48.4pt,62.2pt,27.1pt,70.7pt,89.6pt,82.2pt,122.9pt,64.4pt),
    rows:(62.9pt,) + roster.map(r=>if has(r.at(1)) {auto} else {28.85pt}),
    align:center+horizon,stroke:.5pt,inset:(x:2pt,y:6pt),table.header(
    [序号],[姓名],[性别],[出生日期],[专业技术职称/职务],[最高学位],[专业],[工作单位],[投入本项目的工作时间（人月）],[在项目中承担的任务],[职责分工]
    ),..roster.flatten())
  note([
  备注：1.专业技术职称包括：正高级、副高级、中级、初级、其他；

  2.投入本项目的全时工作时间（人月）是指在项目实施期间该人总共为项目工作的满月度工作量；

  3.职责分工包括项目负责人、技术骨干人员、参与人员，其中项目负责人限 1 人，技术骨干人员数量不得超过总人数的 35%，其余为参与人员。])
}
