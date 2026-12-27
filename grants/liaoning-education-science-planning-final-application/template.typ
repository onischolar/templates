#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show std.heading: set text(size:12pt)
  let named=not meta.is_blind
  let sg=latin-serif+zh-serif
  let he=zh-strong
  let b0(k)=meta.at(k,default:none)
  let val(k)=if b0(k)==none {""}else {b0(k)}
  let pv(k)=if named {val(k)}else {""}
  let slot(k)=slots.at(k,default:none)
  let pri(k)=if named {slot(k)}else {none}
  let has(x)=x not in (none,"",[],[ ])
  let authors=if named {meta.authors.map(a=>a.name)}else {()}
  let lead=if named {if has(pv("lead")) {pv("lead")}else {authors.at(0,default:"")}}else {""}
  let br()=pagebreak(weak:true)
  let tx(a,x,font:sg,bold:false)=text(font:font,size:a,top-edge:a,bottom-edge:0pt,weight:if bold {"bold"}else {"regular"},x)
  let ct(a,x,font:sg,bold:false)=align(center,tx(a,x,font:font,bold:bold))
  let dim=(top:79.4pt,bottom:79.4pt,left:72pt,right:72pt)
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:dim,header:none,footer:context align(center,tx(10.5pt,str(here().page()))))
  set text(font:sg,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  let rect(w,content)=pad(x:(451.3pt - w)/2,block(width:w,breakable:true,above:0pt,below:0pt,content))
  let c(x,n:1,ht:23pt,al:center)=table.cell(colspan:n,align:al+horizon,grid(columns:(1fr,0pt),align:(al+horizon,left+horizon),
    if has(x) {tx(12pt,x)}else {[]},box(width:0pt,height:calc.max(1pt,ht - 7pt))))
  let pairs(items)=items.map(a=>c(a.first(),n:a.last()))
  let h1(x)=block(above:0pt,below:6pt,sticky:true,tx(14pt,x,font:he,bold:true))
  let tall(w,tip,x,min:0pt,signature:none)=rect(w,{
    if has(tip) {
      block(width:100%,above:0pt,below:0pt,sticky:true,inset:6pt,stroke:(top:.55pt,left:.55pt,right:.55pt),tx(12pt,tip))
    }
    block(width:100%,breakable:true,inset:6pt,above:0pt,below:0pt,stroke:.55pt,{
      if has(x) {
        align(left,x)
        context {
          let used=measure(block(width:w - 12pt,above:0pt,below:0pt,x)).height
          if used < min {v(min - used)}
        }
      }else {v(min)}
      if signature!=none {v(14pt);align(right,signature)}
    })
  })
  let linefill(k,x)=grid(columns:(112pt,1fr),align:left+bottom,tx(16pt,k),
    block(width:100%,stroke:(bottom:.5pt),above:0pt,below:0pt,inset:(bottom:2pt),
      if has(x) {tx(16pt,x)}else {[#h(1pt)]}))
  align(left,tx(16pt,[附件 1],font:he))
  align(left,tx(16pt,[LJKGH],font:he,bold:true))
  align(left,block(width:126pt,table(columns:(44.45pt,81.55pt),inset:4pt,stroke:.6pt,align:center+horizon,
    c([课　题#linebreak()批#linebreak()准 编#linebreak()号],ht:64pt),c(pv("grant_no"),ht:64pt))))
  context {
    let extra=calc.max(0pt,measure(block(width:211pt,tx(16pt,meta.title))).height - 16pt)
    v(calc.max(4pt,41pt - .43*extra))
    ct(24pt,[辽 宁 省 教 育 科 学 规 划],font:he,bold:true)
    v(24pt);ct(24pt,[课 题 结 题 · 鉴 定 申 请 书],font:he,bold:true)
    v(14pt);ct(16pt,[(2026 版)],font:he)
    v(calc.max(3pt,62pt - .59*extra))
    pad(x:if extra>75pt {42pt}else {65pt},{
      let fields=(([课 题 类 别],val("category_name")),([学 科 分 类],val("discipline")),([课 题 名 称],meta.title),
        ([课题主持人],lead),([所 在 单 位],pv("institution")),([填 表 日 期],pv("form_date")))
      for (i,q) in fields.enumerate() {
        linefill(..q)
        if i < 5 {v(calc.max(11pt,17pt - .055*extra))}
      }
    })
    v(calc.max(14pt,53pt - .52*extra));ct(16pt,[辽宁省教育科学规划领导小组办公室制],font:he)
    v(10pt);ct(16pt,[2026 年 8 月])
  }
  br()
  ct(16pt,[申　请　者　的　声　明],font:he);v(13pt)
  {
    set par(leading:13pt,spacing:13pt,first-line-indent:(amount:24pt,all:true),justify:true)
    par([一、本人认可所填写的《辽宁省教育科学规划立项课题结题·鉴定申请书（2026版）》（以下简称为《结题申请书》）为有约束力的协议，并承诺对所填写的《结题申请书》所涉及各项内容的真实性负责，保证本申请结题的研究成果不存在知识产权争议。同意辽宁省教育科学规划领导小组办公室（以下简称为“省教育科学规划办公室”）有权使用《结题申请书》所有数据和资料，并信守了以下承诺：])
    par([1．遵守了国家《著作权法》和《专利法》等法律法规，遵守了《辽宁省教育科学规划课题管理办法》、《辽宁省教育科学规划课题结题鉴定实施细则》规定。])
    par([2．遵循了科学研究规范与管理规范，科学设计研究方案，采用恰当研究方法，如期地完成了研究任务，并取得了预期研究成果。])
    par([3．恪守了学术道德。研究过程真实，没有以任何方式抄袭、剽窃或侵吞他人学术成果，没有任何伪注、伪造、篡改文献和数据等学术不端行为。成果真实，以明确的方式标明课题主持人和参与者在课题研究及研究成果中的各自贡献。客观、公正、准确地介绍和评论已有学术成果。凡引用他人的观点、方案、资料、数据等均加以注释和如实说明。])
    par([二、本人完全了解省教育科学规划办公室有关管理规定，完全意识到本声明的法律后果由本人承担。特授权省教育科学规划办公室，有权保留并向有关部门或机构报送本研究成果的原件、复印件、摘要和电子版；有权公布本研究成果的全部或部分内容，以影印、缩印、扫描、出版等形式复制、保存、汇编本研究成果，以供他人查阅和借阅；有权推广本研究成果，允许将本研究成果通过内部报告、学术会议、专业报刊、大众媒体、专门网站、评奖等形式进行宣传、试验和培训。])
  }
  v(10pt);tx(14pt,[特此声明。]);v(22pt)
  align(center,[申请者（手签）：＿＿＿＿＿＿＿＿＿＿#linebreak()#v(13pt)年　　　　月　　　日])
  br()
  ct(18pt,[填　表　说　明],font:he);v(30pt)
  {
    set text(size:14pt,top-edge:14pt)
    set par(first-line-indent:(amount:28pt,all:true),leading:16pt,spacing:16pt,justify:true)
    par([一、本申请书一式一份。打印与复印请用 A3 或者 A4，中缝或者左侧装订。申请者签名处，不得用打印字代替。所提交材料一律不予退还。])
    par([二、封面处“课题批准编号”及“课题类别”，按《辽宁省教育科学规划课题立项通知书》填写。])
    par([三、“工作报告”“研究报告”“成果公报”的写作要求（包括字数限制）详见该栏目的“内容提示”，可自行加页。])
    par([四、申请免于鉴定评审的课题，在相应栏目处进行说明，且须符合有关条件并提供佐证。])
    par([五、本《结题申请书》须经课题主持人所在单位审核，签署明确意见，承担信誉保证并加盖公章后上报。中小学校、幼儿园须由市教育科学规划办公室、沈抚示范区教研室初审并加盖公章后统一上报。])
    par([六、随本《结题申请书》须另行提交电子版。])
  }
  br()
  let parse(k,n)=pv(k).split("\n").filter(x=>x!="").map(x=>{
    let r=x.split("｜")
    range(n).map(i=>r.at(i,default:""))
  })
  let first=parse("team",4)
  let team=if first.len()>0 {first}else {authors.filter(a=>a!=lead).map(a=>(a,"","",""))}
  let given=([课题名称],meta.title,[成果名称],val("result"),[主持人姓名],lead)
  let col=(840,720,360,900,720,360,360,1620,360,180,1080,1872).map(i=>i*1fr)
  let seal=[公　章#linebreak()#v(10pt)年　月　日]
  let m=(1,2,4,1,4)
  let teamrows=range(15).map(i=>{
    let p=team.at(i,default:("","","",""))
    (str(i+1),..p).zip(m).map(a=>c(a.first(),n:a.last(),ht:25pt))
  })
  h1([一、基本情况])
  rect(468.6pt,table(columns:col,stroke:.55pt,inset:(x:4pt,y:3.5pt),align:center+horizon,
    ..pairs((([课题名称],2),(meta.title,10),([成果名称],2),(val("result"),10),
      ([主持人姓名],2),(lead,3),([课题批准时间与批准编号],5),([#val("grant_time")　#pv("grant_no")],2),
      ([工作单位],4),(pv("institution"),8),([通讯地址],4),(pv("address"),8),
      ([联系电话],2),([手机：#pv("mobile")　固定：#pv("landline")],7),([邮编],2),(pv("postal"),1),
      ([免于鉴定],2),(if has(val("exemption")) {val("exemption")}else {[是 / 否]},4),([电子信箱],3),(pv("email"),3)))))
  rect(468.6pt,table(columns:col,stroke:.55pt,inset:(x:4pt,y:3.5pt),align:center+horizon,
    table.header(c([课题组主要成员名单（不含主持人限填15人）],n:12),
      ..pairs(([序号],[姓 名],[工作单位],[职务和职称],[承担任务]).zip(m)),repeat:true),
    ..teamrows.flatten()))
  br()
  h1([二、工作报告])
  tall(468.6pt,[内容提示：本课题主要的研究过程与活动（开题、中期研讨和结题论证以及学术活动等方面情况）；本课题的研究计划执行与变更情况（课题主持人、课题名称、研究内容、成果形式、管理单位、完成时间等）；研究计划与研究目标完成情况。（不超过2000字）],slot("abstract"),min:558pt)
  br()
  h1([三、研究报告])
  let research=[
    #slot("body")
    #if (slots.at("bibliography",default:none) not in (none,[],[ ])) {v(8pt);({render-bib(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}})}
  ]
  tall(471.6pt,[内容提示：问题界定与研究内容；研究目的、意义；理论基础与实践进展；研究方法、路线；研究结论或对策建议等。（1.5万字左右）],research,min:584pt)
  br()
  h1([四、课题主持人以及参与者取得的阶段性研究成果])
  let matrix(k,n,cols,heading,x,min:4,ht:19pt,limit:none)={
    let raw=parse(k,n)
    let data=if limit==none {raw}else {raw.slice(0,calc.min(limit,raw.len()))}
    rect(447pt,table(columns:cols,stroke:.55pt,inset:(x:4pt,y:3.5pt),align:center+horizon,
      table.header(c(heading,n:n,ht:ht),..x.map(a=>c(a,ht:ht)),repeat:true),
      ..range(calc.max(min,data.len())).map(i=>data.at(i,default:range(n).map(j=>"")).map(x=>c(x,ht:ht))).flatten()))
  }
  matrix("achievements",6,(.75fr,1fr,1.2fr,2.2fr,2.5fr,1fr),[研究成果],([序号],[作者],[成果形式],[成果名称],[刊物名称／出版社],[发表时间]))
  matrix("prizes",5,(.75fr,1.35fr,2fr,1.2fr,3fr),[成果获得奖励情况],([序号],[获奖者姓名],[奖励名称],[获奖时间],[颁发部门及颁发文件号]))
  v(8pt);h1([五、申请免于鉴定评审])
  tall(447pt,[],[
    申请免鉴定理由及其证明材料复印件粘贴（可加页）：
    #if has(pri("exemption-reasons")) {v(8pt);pri("exemption-reasons")}
  ],min:226pt)
  br()
  h1([六、课题组建议回避评审的专家名单])
  matrix("recusals",4,(1380,1260,1080,5220).map(i=>i*1fr),
    [课题组可提出可能影响评价公正性的专家并建议其回避。建议回避评审的专家人数不得超过2人。],
    ([姓 名],[单位],[职 称],[建议回避评审的理由]),min:2,ht:27pt,limit:2)
  v(8pt);h1([七、课题资助经费总决算])
  let years=pv("fund_years").split("｜").filter(x=>x!="")
  let expenses=parse("expenses",7)
  let sums=pv("expense_total").split("｜")
  rect(447pt,table(columns:(2.1fr,1fr,1fr,1fr,1fr,1fr,1.6fr),stroke:.55pt,inset:(x:4pt,y:3.5pt),align:center+horizon,
    c([资助总金额],n:2,ht:28pt),c([#pv("fund_total")　元],n:5,ht:28pt),
    table.header(c([经费使用情况],n:7,ht:25pt),c([年度#linebreak()开支项目],ht:35pt),
      ..range(5).map(i=>c([#years.at(i,default:"") 年],ht:35pt)),c([总计],ht:35pt),repeat:true),
    ..range(calc.max(6,expenses.len())).map(i=>expenses.at(i,default:("","","","","","","")).map(x=>c(x,ht:39pt))).flatten(),
    c([合计],ht:39pt),..range(6).map(i=>c(sums.at(i,default:""),ht:39pt))))
  br()
  h1([八、中小学审核意见])
  tall(458.6pt,[本课题研究的实施与管理是否符合辽宁省教育科学规划立项课题管理的有关规定；成果是否达到鉴定要求；课题管理和经费使用是否符合规定。是否同意鉴定（或同意免于鉴定）。],pri("school-opinion"),min:169pt,signature:seal)
  v(13pt);h1([九、市教育科学规划办公室、高校审核意见])
  tall(460.1pt,[本课题研究的实施与管理是否符合辽宁省教育科学规划立项课题管理的有关规定；是否同意本课题参加本次结题鉴定。],pri("institution-opinion"),min:166pt,signature:seal)
  br()
  h1([十、课题成果公报（限6000字以内）])
  tall(471.6pt,[内容提示：课题基本信息（课题名称、批准编号、课题类别、课题主持人〔姓名、专业技术职务、工作单位〕、课题成员〔限填15人〕等）；课题研究成果与对策建议（课题研究意义和价值、主要内容、研究方法、研究结论、对策建议、主要成果与影响等）],slot("bulletin"),min:549pt)
}
