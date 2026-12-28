#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let interdisciplinary=meta.at("project_kind",default:"general")=="interdisciplinary"
  let authority=(
    "二、正文",
    "（请勿删除或改动下述提纲标题及括号中的文字）",
    "（一）群体的构成（建议不超过2000字）",
    "简述群体形成的背景及过程、合作基础、专业结构和年龄结构等，着重阐述群体围绕共同研究目标合作开展创新研究的能力和潜力。",
    "（二）主要学术成绩、创新点及其科学意义（建议不超过5000字）",
    "着重阐述学术带头人和研究骨干近年来在基础研究方面所取得研究成果的创新性和科学价值，在推动科学前沿发展和满足国家重大需求方面取得的成绩，在国内外同行中学术水平和优势；学术带头人的学术影响力，把握研究方向、凝练重大科学问题的能力，组织协调能力以及在研究群体中的凝聚力。",
    "（三）拟开展的研究工作（建议不超过2000字）",
    "围绕群体未来的研究方向和奋斗目标，着重阐述学术带头人带领团队拟解决的科学问题，以及研究方案的可行性等。",
    "（四）其他需要说明的情况",
    "1. 申请人同年申请不同类型的国家自然科学基金项目情况（列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系；已收到自然科学基金委不予受理或不予资助决定的，无需列出)。",
    "2. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在同年申请或者参与申请国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因。",
    "3. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在与正在承担的国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因。",
    "4. 申请人和主要参与者同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）。",
    "5. 其他。",
  )
  let cross=(
    "二、正文（交叉专用）",
    "（请勿删除或改动下述提纲标题及括号中的文字）",
    "（一）群体的构成（建议不超过2000字）",
    "简述群体形成的背景及过程、合作基础、专业结构和年龄结构等,着重阐述群体围绕共同研究目标合作开展创新研究的能力和潜力。",
    "（二）主要学术成绩、创新点及其科学意义（建议不超过5000字）",
    "着重阐述学术带头人和研究骨干近年来在基础研究方面所取得研究成果的创新性和科学价值，在推动科学前沿发展和满足国家重大需求方面取得的成绩，在国内外同行中学术水平和优势；学术带头人的学术影响力，把握研究方向、凝练重大科学问题的能力，组织协调能力以及在研究群体中的凝聚力。",
    "（三）拟开展的研究工作（建议不超过2000字）",
    "围绕源于多学科交叉的共性科学问题或须结合多学科研究手段解决的重大科学问题，阐述拟开展研究工作的研究内容、方案（包括项目研究方案、人才培养方案以及科学普及方案）、创新点、可能产生的重大突破及对社会发展的推动作用等。",
    "（四）其他需要说明的问题",
    "1. 申请人同年申请不同类型的国家自然科学基金项目情况（列明同年申请的其他项目的项目类型、项目名称信息，并说明与本项目之间的区别与联系)；已收到自然科学基金委不予受理或不予资助决定的，无需列出）。",
    "2. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在同年申请或者参与申请国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，申请或参与申请的其他项目的项目类型、项目名称、单位名称、上述人员在该项目中是申请人还是参与者，并说明单位不一致原因。",
    "3. 具有高级专业技术职务（职称）的申请人或者主要参与者是否存在与正在承担的国家自然科学基金项目的单位不一致的情况；如存在上述情况，列明所涉及人员的姓名，正在承担项目的批准号、项目类型、项目名称、单位名称、起止年月，并说明单位不一致原因。",
    "4. 申请人和主要参与者同年以不同专业技术职务（职称）申请或参与申请科学基金项目的情况（应详细说明原因）。",
    "5. 其他。",
  )
  let outline=if interdisciplinary{cross}else{authority}
  let fixed-blue=rgb("#0070c0")
  let selected(k)=slots.at(k,default:none)
  let has(k)=selected(k) not in (none,[])
  let original(s,ink:fixed-blue,weight:"regular",pitch:21pt,after:3.1pt,stick:false)=block(width:100%,sticky:stick,below:after + pitch - 14pt,{
    set par(first-line-indent:0pt,leading:pitch - 14pt,spacing:pitch - 14pt,justify:true)
    [#h(21pt)#text(fill:ink,weight:weight,s)]
  })
  let fill(k)=if has(k){
    v(8pt)
    text(fill:black,selected(k))
    if k=="research-work" and has("bibliography"){
      original("参考文献",ink:black,weight:"bold",stick:true)
      render-bib(selected("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt)
    }
  }
  set document(title:"国家自然科学基金创新研究群体项目申请书正文",author:())
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,numbering:none)
  set text(font:zh-kai+latin-serif,lang:"zh",size:14pt,top-edge:14pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:28pt,all:true),leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:"1.1")
  show std.heading: set text(size:14pt)
  show heading: it=>block(sticky:true,above:6pt,below:6pt,text(weight:"bold",it.body))
  show figure.where(kind:image): it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  if interdisciplinary{
    original(outline.at(0),ink:black,weight:"bold",stick:true)
    original(outline.at(1),weight:"bold",stick:true)
  }else{
    original([#text(fill:black,weight:"bold",outline.at(0))#text(fill:fixed-blue,weight:"bold",outline.at(1))],
      weight:"bold",stick:true)
  }
  for (i,k) in ("body","achievements","research-work").enumerate(){
    let j=2+2*i
    original(outline.at(j),weight:"bold",pitch:if i==1{20pt}else{21pt},stick:true)
    original(outline.at(j+1),pitch:if i==1{20pt}else{21pt},stick:has(k))
    fill(k)
    if i < 2 {v(25pt)}
  }
  v(9pt)
  original(outline.at(8),weight:"bold",stick:true)
  for (i,k) in ("other-applications","application-units","active-project-units","dual-roles","other").enumerate(){
    original(outline.at(9+i),pitch:22pt,after:7.8pt,stick:has(k) or (k=="dual-roles" and not has("other")))
    fill(k)
    if i < 4 {v(12pt)}
  }
  if has("bibliography") and not has("research-work"){
    original("参考文献",ink:black,weight:"bold",stick:true)
    render-bib(selected("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt)
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    show heading:it=>context block(sticky:true,above:6pt,below:6pt,text(weight:"bold",if it.numbering==none{it.body}else{[#numbering(it.numbering,..counter(heading).at(it.location())) #it.body]}))
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has("appendix"){render-appendix(selected("appendix"))}
}
