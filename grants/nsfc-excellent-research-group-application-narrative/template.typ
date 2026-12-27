#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show std.heading: set text(size:14pt)
 let cross=meta.at("project_kind",default:"general")=="interdisciplinary"
 let general = (
  "二、正文：请参照以下提纲撰写，要求内容翔实、清晰，层次分明。（请勿删除或改动下述提纲标题及括号中的文字）",
  "（一）卓越研究群体项目的背景情况",
  "1. 研究领域与方向；",
  "2. 研究团队构成（学术带头人及骨干成员合计不多于 5 人，依托单位及合作研究单位数量合计不得超过 3 个）；",
  "3. 已取得的研究工作基础积累及水平，包括创新性研究成果、在国内外同行中的水平及优势；",
  "4. 获得国家自然科学基金及其他科技计划的资助情况。",
  "（二）拟开展的研究工作",
  "1. 主要研究方向、关键科学问题与研究内容，包括研究价值、创新点和科学意义；",
  "2. 研究方案，包括合作者的分工、学科交叉融合研究计划等；",
  "3. 近五年的预期目标和可能取得的重大突破，以及十年的总体目标。",
  "（三）支撑与保障条件",
  "1. 具备的仪器设备及基础数据资料等；",
  "2. 依托单位承诺的科研条件。",
  "（四）其他需要说明的情况",
  "1. 申请人同年申请不同类型的国家自然科学基金项目情况（列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系；已收到自然科学基金委不予受理或不予资助决定的无需列出)；",
  "2. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在同年申请或者参与申请国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因；",
  "3. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在与正在承担的国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因；",
  "4. 申请人和主要参与者同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）；",
  "5. 其他。",
)
 let inter = (
  "二、正文（交叉专用）：请参照以下提纲撰写，要求内容翔实、清晰，层次分明。（请勿删除或改动下述提纲标题及括号中的文字）",
  "（一）卓越研究群体项目的背景情况",
  "1. 研究领域与方向;",
  "2. 研究团队构成（学术带头人及骨干成员合计不多于 5 人，依托单位及合作研究单位数量合计不得超过 3 个）；",
  "3. 已取得的研究工作基础积累及水平，包括创新性研究成果、在国内外同行中的水平及优势；",
  "4. 获得国家自然科学基金及其他科技计划的资助情况。",
  "（二）拟开展的研究工作",
  "1. 主要研究方向、关键科学问题与研究内容，包括研究价值、创新点和科学意义；",
  "2. 研究方案，包括合作者的分工、学科交叉融合研究方案、人才培养方案、科学普及方案等；如有共同申请人，需说明共同申请的必要性；",
  "3. 近五年的预期目标和可能取得的重大科学突破及对社会发展的推动作用，以及十年的总体目标。",
  "（三）支撑与保障条件",
  "1. 具备的有利于开展交叉科学研究的仪器设备及基础数据资料等；",
  "2. 依托单位承诺的科研条件。",
  "（四）其他需要说明的情况",
  "1. 申请人同年申请不同类型的国家自然科学基金项目情况（列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系；已收到自然科学基金委不予受理或不予资助决定的无需列出)；",
  "2. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在同年申请或者参与申请国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因；",
  "3. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在与正在承担的国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因；",
  "4. 申请人和主要参与者同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）；",
  "5. 其他。",
)

 let outline=if cross{inter}else{general}
 let blue=rgb("#0070c0")
 let val(k)=slots.at(k,default:[])
 let has(x)=x!=none and x!=[] and x!=[ ] and x!=""
 set document(title:meta.title,author:())
 set page(paper:"a4",margin:(left:85.05pt,right:85.05pt,top:85.05pt,bottom:70.9pt))
 set text(font:zh-kai+latin-serif,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt)
 set par(first-line-indent:(amount:28pt,all:true),leading:11pt,spacing:11pt,justify:true)
 let fixed(body,pitch:25pt,weight:"regular",fill:blue,sticky:false,after:0pt)=block(width:100%,sticky:sticky,above:0pt,below:after + pitch - 14pt,{
   set par(first-line-indent:0pt,leading:pitch - 14pt,spacing:pitch - 14pt,justify:true)
   [#h(21pt)#text(weight:weight,fill:fill,body)]
 })
 let field(k)=if has(val(k)) {block(width:100%,above:6pt,below:6pt,text(fill:black,val(k)))}
 let intro = if cross {"二、正文（交叉专用）"}else{"二、正文"}
 fixed([#text(fill:black,weight:"bold",intro)#text(fill:black)[：请参照以下提纲撰写，要求内容翔实、清晰，层次分明。]#text(fill:blue,weight:"bold")[（请勿删除或改动下述提纲标题及括号中的文字）]],pitch:22pt,sticky:true)
 show figure.where(kind:image): it=>context{
   let gap=text.size+par.leading
   if it.placement==none {block(above:gap,below:gap,it)}
   else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 let groups=(("body","team-structure","previous-research","research-funding"),("research-direction","research-plan","objectives"),("facilities","support"),("other-applications","application-units","active-project-units","dual-roles","other"))
 let n=1
 for (i,keys) in groups.enumerate() {
   if cross and i==2 {v(25pt)}
   fixed(outline.at(n),weight:"bold",pitch:if i==3{22pt}else{25pt},sticky:true)
   n+=1
   for k in keys {
     let item = outline.at(n)
     let styled = if not cross and i < 3 { [#text(weight:"regular",item.slice(0,2))#text(weight:"bold",item.slice(2))] } else {item}
     fixed(styled,weight:if i < 3 {"bold"}else{"regular"},pitch:if i==3{22pt}else{25pt},sticky:has(val(k)) or (k=="dual-roles" and not has(val("other"))),after:if i==3 {if cross {6pt}else{7.8pt}}else{0pt})
     field(k); n+=1
   }
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(slots.bibliography)}
}
