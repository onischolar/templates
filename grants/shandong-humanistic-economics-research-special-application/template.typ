#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let promise = "本人已认真阅读《山东省社会科学规划“人文经济学研究专项”申报公告》，承诺对本《申请书》中所填内容的真实性和有效性负责，保证没有知识产权争议。课题组成员均已征得对方同意。如获准立项，以本《申请书》为有法律约束力的协议，遵守山东省社会科学规划研究项目有关规定，遵守学术规范，恪守科研诚信，严格按计划认真开展研究工作，取得预期研究成果。山东省哲学社会科学工作办公室有权使用本《申请书》所有数据和资料。《申请书》填报失实或违反有关规定，本人愿承担全部责任。"
#let instructions = ("1.《申请书》请用计算机填写，所有表格均可加行加页，排版清晰。",
 "2.封面“选题序号”填写《申报公告》发布的选题序号（阿拉伯数字）；“项目类别”填写“重点项目”；“课题名称”按申报选题相关要求拟定；“申请人”限填1人；“责任单位”填写项目经费管理单位，按单位或部门公章填写全称。",
 "3.“表一数据表”部分栏目填写说明：",
 "课题名称、申请人、责任单位——与封面相同。",
 "关键词——按研究内容设立，一般不超过3个，词与词之间空一格。",
 "通讯地址——填写详细地址。",
 "预期成果——填写最终成果形式，可选填多项。字数以中文千字为单位。",
 "申请经费——按5万元额度填写。",
 "4.《申请书》一式6份，统一用A3纸双面印制、中缝装订，经责任单位审核盖章。",)
#let argument = ("本表参照以下提纲撰写，要求逻辑清晰，主题突出，层次分明，内容翔实，排版清晰。除“研究基础”填在表三外，本表内容与《课题论证活页》内容一致。",
 "1.[选题依据]  国内外相关研究的学术史梳理及研究动态；本课题相对于已有研究的独",
 "2.[研究内容]  本课题的主要目标、重点难点、总体框架等。",
 "3.[思路方法]  本课题研究的基本思路、具体研究方法、研究计划及其可行性等。",
 "4.[创新之处]  在学术思想、学术观点、研究方法等方面的特色和创新。",
 "5.[预期成果]  成果形式、宣传转化及预期学术价值和社会效益等。",
 "6.[参考文献]  开展本课题研究的主要参考文献。",)
#let basis = ("本表参照以下提纲撰写，要求填写内容真实准确。",
 "1.[学术简历]  申请人的主要学术简历、学术兼职，在相关研究领域的学术积累和贡",
 "2.[研究基础]  申请人前期相关代表性研究成果、核心观点及社会评价等。",
 "3.[承担项目]  申请人承担的各级各类科研项目情况，包括项目名称、资助机构、资",
 "4.[与已承担项目或博士论文的关系]  凡以各级各类科研项目或博士学位论文（博士后",
 "5.[条件保障]  完成本课题研究的时间保证、资料设备等科研条件。",
 "说明：前期相关代表性研究成果限报5项，成果名称、成果形式（如论文、专著、研究报告等）须与《课题论证活页》相同，活页中不能填写的成果作者姓名、单位、刊物或出版社名称、发表或出版时间等信息要在本表中加以注明。申请人承担的已结项或在研项目、与本课题无关的成果等不能作为前期成果填写。合作者注明作者排序。",)
#let audit = "申请书所填写的内容是否属实；申请人和课题组成员的政治业务素质是否适合承担本课题的研究工作；本单位能否提供完成本课题所需的时间和条件；本单位是否同意承担本项目的管理任务和信誉保证。"
#let reason = "1．选题不当，不符合资助条件；2．课题论证不充分；3．负责人的素质或水平不适宜承担此项目；4．课题组力量不强或分工不当；5．资料准备不够；6．最终成果不明确；7．不具备完成本项目所需的其他条件；8．经过比较，本课题有更合适的承担人；9．其他原因（加以说明）。"
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let get(k)={let s=meta.at(k,default:"");if s==none {""} else {s}}
  let pv(k)=if blind {""} else {get(k)}
  let split(s)=s.replace("｜","|").split("|")
  let at(s,i)=s.at(i,default:"")
  let col(s,i)=at(split(s),i)
  let lines(s)=s.split("\n").filter(x=>x!="").map(split)
  let authors=if blind {()} else {meta.authors}
  let lead=authors.at(0,default:(:));let team=authors.slice(calc.min(1,authors.len()))
  let aff(a)=a.at("affiliation_list",default:()).map(x=>x.name).join("；")
  let unit=if pv("institution")=="" {aff(lead)} else {pv("institution")}
  let slot(k)=slots.at(k,default:[])
  let br()=pagebreak(weak:true)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:zh-serif,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt)
  let numbering=state("form-body",false)
  set page(paper:"a4",margin:(left:62.5pt,right:46.2pt,top:99pt,bottom:68pt),footer:context {
    if numbering.get() {align(center,text(font:latin-serif,size:10.5pt,counter(page).display("1")))}
  })
  let rule()=place(top+left,dx:8.4pt,dy:-44.7pt,line(length:453.6pt,stroke:.85pt))
  let w(s,b)=context {
    for y in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=y.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width<=b {text(t)}
      else {let k="";for c in t.clusters(){if k!="" and measure(text(k+c)).width>b {text(k);linebreak();k=c} else {k+=c}};text(k)}
    }
  }
  let cover(f)={
    pad(left:8.4pt,text(font:zh-sans,size:16pt)[选题序号：#if get("topic")=="" {box(width:47pt,stroke:(bottom:.65pt))} else {get("topic")}])
    v(70pt*f)
    pad(right:18pt,align(center,{set par(leading:21pt,spacing:21pt);set text(size:26pt,font:zh-serif,weight:"bold");[山东省社会科学规划#linebreak()人文经济学研究专项#linebreak()申　请　书]}))
    v(79pt*f)
    pad(left:75.5pt,right:87pt,{
      set text(font:zh-sans,size:16pt)
      for (a,b) in (([项目类别],"重点项目"),([课题名称],meta.title),([申 请 人],lead.at("name",default:"")),([责任单位],unit),([填表日期],pv("submitted"))) {
        grid(columns:(72pt,1fr),align:left+bottom,a,block(width:100%,above:0pt,below:0pt,inset:(bottom:3pt),stroke:(bottom:.65pt),if b=="" {box(height:16pt)} else {w(b,244pt)}))
        v(35pt*f)
      }
    })
    v(23pt*f)
    align(center,text(font:zh-sans,size:16pt)[山东省哲学社会科学工作办公室#linebreak()2026 年 3 月制])
  }
  rule()
  context {
    let s=calc.max(0pt,measure(block(width:249pt,text(size:16pt,meta.title))).height - 26pt) + calc.max(0pt,measure(block(width:249pt,text(size:16pt,unit))).height - 26pt)
    let fit(l:0.0,h:1.0,n:9)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:486pt,cover(f))).height < 680pt - calc.min(105pt,s) {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cover(fit())
  }
  br();numbering.update(true);counter(page).update(1);rule()
  let hd(x)=block(above:0pt,below:5pt,text(font:zh-sans,weight:"bold",size:15pt,x))
  let center-hd(x)=align(center,text(font:zh-sans,weight:"bold",size:16pt,x))
  let space(h,z)=grid(columns:(0pt,1fr),align:center+horizon,box(height:h),z)
  let tcol(a,b)=repeat-table(a,b)
  if not blind {
    center-hd([申请人承诺]);v(10pt)
    text(font:zh-fangsong,size:14pt)[　　#promise]
    v(25pt);block(width:100%,breakable:false,align(right)[申请人（签章）　　　　　#linebreak()年　　　月　　　日　　　　　])
    v(25pt)
  }
  center-hd([填写说明]);v(8pt)
  for p in instructions {text(font:zh-fangsong,size:12pt,p);parbreak()}
  br();rule();hd([一、数据表]);v(15pt)
  let a=pv("lead_profile")
  let ds=(27pt,53pt,54pt,47pt,49pt,53pt,65pt,69pt,69pt)
  let td(n,z)=table.cell(colspan:n,z)
  let input(z,m)=w(z,m)
  table(columns:ds,stroke:.55pt,inset:3pt,align:center+horizon,
    td(2,space(30pt,[课题名称])),td(7,w(meta.title,359pt)),
    td(2,space(30pt,[关 键 词])),td(7,w(get("keywords"),359pt)),
    td(2,space(30pt,[研究类型])),td(7,if get("research_kind")=="" {[A.基础研究　B.应用研究　C.综合研究　D.其他研究]} else {w(get("research_kind"),359pt)}),
    td(2,space(30pt,[申 请 人])),input(lead.at("name",default:""),41pt),[性别],input(col(a,0),38pt),[民族],input(col(a,1),54pt),[出生日期],input(col(a,2),55pt),
    td(2,space(30pt,[行政职务])),input(col(a,3),41pt),td(2,[专业职称]),input(col(a,4),43pt),[研究专长],td(2,input(col(a,5),118pt)),
    td(2,space(30pt,[最后学历])),input(col(a,6),41pt),td(2,[最后学位]),input(col(a,7),43pt),[担任导师],td(2,input(col(a,8),118pt)),
    td(2,space(30pt,[责任单位])),input(unit,41pt),td(2,[联系电话]),input(col(a,9),43pt),[电子邮箱],td(2,input(col(a,10),118pt)),
    td(2,space(30pt,[通讯地址])),td(5,if col(a,11)=="" {[省（区、市）　市（县）　街（路）　号]} else {input(col(a,11),238pt)}),[邮政编码],input(col(a,12),55pt))
  let profile=lines(pv("team_profile"))
  let th=([姓名],[出生年月],[专业职称],[学历],[学位],[工作单位],[研究专长],[本人签字])
  table(columns:ds,stroke:.55pt,inset:3pt,align:center+horizon,
    table.header(repeat:true,[课题组成员],..th.map(x=>space(30pt,x))),
    ..range(if team.len()==0 {6} else {team.len()}).map(i=>{
      let a=team.at(i,default:(:));let r=profile.at(i,default:());let v=(a.at("name",default:""),at(r,0),at(r,1),at(r,2),at(r,3),aff(a),at(r,4),"")
      ([],..v.enumerate().map(((j,z))=>table.cell(breakable:false,
        if j==0 {space(26pt,w(z,ds.at(j+1) - 7pt))} else {w(z,ds.at(j+1) - 7pt)})))
    }).flatten())
  table(columns:ds,stroke:.55pt,inset:3pt,align:center+horizon,
    td(2,[预期成果]),td(5,if get("outcome_forms")=="" {[A.专著　B.理论文章　C.学术论文　D.研究报告]} else {w(get("outcome_forms"),238pt)}),[最终成果字数（千字）],input(get("wordcount"),55pt),
    td(2,space(29pt,[申请经费（万元）])),td(2,input(pv("requested_amount"),84pt)),td(2,[预计完成时间]),td(3,if get("due")=="" {[年　　月　　日]} else {input(get("due"),170pt)}))
  let area(title,help,z,min,note:none)={
    br();rule();hd(title);v(15pt)
    block(width:100%,above:0pt,below:0pt,stroke:.55pt,inset:8pt,breakable:true,context {
      let p={for v in help {text(v);parbreak()}}
      let c=if measure(block(width:470pt,z)).height < 1pt {p} else {z}
      c;let h=measure(block(width:470pt,c)).height;if h < min {v(min - h)}
    })
    if note!=none {v(5pt);text(size:11pt,note)}
  }
  let arg={slot("body");if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}}
  area([二、课题论证],argument,arg,600pt)
  if not blind {area([三、完成课题研究的基础和保证],basis.slice(0,basis.len() - 1),slot("foundation"),508pt,note:basis.last())}
  br();rule();hd([四、预期研究成果])
  let output(y)={
    let cs=if y {(26pt,29pt,73pt,140pt,71pt,64pt,83pt)} else {(26pt,30pt,108pt,160pt,77pt,85pt)}
    let r=lines(pv(if y {"final_rows"} else {"interim_rows"}))
    let labels=if y {([序号],[完成时间],[最终成果名称],[成果形式],[预计字数（千字）],[参加人])} else {([序号],[研究阶段（起止时间）],[阶段成果名称],[成果形式],[参加人])}
    let n=if r.len()==0 {if y {4} else {7}} else {r.len()}
    let side=if y {"最终研究成果"} else {"主要阶段性成果"}
    let top=labels.map(p=>space(28pt,p))
    let body=range(n).map(i=>{
      let q=r.at(i,default:())
      let cells=labels.enumerate().map(((j,_))=>table.cell(breakable:false,if j==0 {space(28pt,w(at(q,j),cs.at(j+1) - 7pt))} else {w(at(q,j),cs.at(j+1) - 7pt)}))
      if r.len()==0 {cells} else {( [],..cells)}
    }).flatten()
    if r.len()==0 {
      table(columns:cs,stroke:.55pt,inset:3pt,align:center+horizon,
        table.cell(rowspan:n+1,align:center+horizon,{set par(leading:5pt,spacing:5pt);text(side.clusters().join("\n"))}),
        ..top,..body)
    } else {
      table(columns:cs,stroke:.55pt,inset:3pt,align:center+horizon,
        table.header(repeat:true,table.cell(colspan:cs.len(),text(size:11pt,side)),[],..top),..body)
    }
  }
  output(false);output(true)
  if not blind {
    block(width:100%,breakable:false,{
      v(14pt);hd([五、经费概算]);let f=pv("finance")
      table(columns:(74pt,48pt,161pt,203pt),stroke:.55pt,inset:4pt,align:center+horizon,
        [],[序号],[经费开支科目],[金额],
        table.cell(rowspan:3,[直接费用]),[1],space(23pt,[业务费]),[#w(col(f,0),147pt) 万元],
        [2],space(23pt,[劳务费]),[#w(col(f,1),147pt) 万元],
        [3],space(23pt,[设备费]),[#w(col(f,2),147pt) 万元],
        [间接费用],td(2,[]),[#w(col(f,3),147pt) 万元],
        [合计],td(2,[]),[#w(col(f,4),147pt) 万元])
      [注：经费开支科目参见《山东省社会科学规划研究资金管理办法》（鲁财文〔2022〕8号）。]
    })
    br();rule();hd([六、责任单位审核意见])
    block(width:100%,stroke:.55pt,inset:8pt,above:0pt,below:0pt,breakable:false,{
      text(audit);v(197pt)
      grid(columns:(1fr,1fr),align:center,[单位科研管理部门公章#linebreak()年　　　月　　　日],[单 位 公 章#linebreak()年　　　月　　　日])
    })
    v(18pt);hd([七、学科评审组评审意见])
    let sign=[学科组长签字：　　　　　　　　　　　　年　　月　　日]
    table(columns:(108pt,45pt,84pt,50pt,100pt,99pt),stroke:.55pt,inset:5pt,align:center+horizon,
      [学科组人数],[],[实到人数],[],[表决结果],[],
      [赞成票],[],[反对票],[],[弃权票],[],
      [学科专家组建议立项意见],td(5,align(left,{v(70pt);sign})),
      [评审未通过原因],td(5,align(left,{text(reason);v(24pt);sign})))
  }
}
