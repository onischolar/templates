#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let a=if blind {()}else{meta.authors}
  let lead=a.at(0,default:(:))
  let name(x)=x.at("name",default:"")
  let d(k)={let x=meta.at(k,default:"");if x==none {""}else{str(x)}}
  let p(k)=if blind {""}else{d(k)}
  let unit(x)=x.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let split(s)=s.replace("｜","|").split("|")
  let rows(s)=s.split(";").filter(x=>x!="").map(split)
  let at(xs,i)=xs.at(i,default:"")
  let ss(k)=slots.at(k,default:[])
  let safe(x,w)=context {
    let s=if x==none {""}else{str(x)}
    for m in s.matches(regex("[!-~]+|[^!-~]+")) {
      let z=m.text
      if z.match(regex("^[!-~]+$"))==none or measure(text(z)).width<=w {text(z)}
      else {
        let v=""
        for c in z.clusters() {if v!="" and measure(text(v+c)).width>w {text(v);linebreak();v=c}else{v+=c}}
        text(v)
      }
    }
  }
  let linefill(w)=box(width:w,height:.55pt,baseline:-2pt,fill:black)
  let fillin(x,w)=if x==none or x=="" {linefill(w)}else{underline(safe(x,w))}
  let td(n,x)=table.cell(colspan:n,x)
  let minrow(y,x)=grid(columns:(0pt,1fr),align:horizon,box(height:y),x)
  let h1(x)=block(sticky:true,above:13pt,below:12pt,text(font:zh-sans,size:15pt,x))
  let frame(min,x)=block(width:100%,inset:7pt,stroke:.6pt,above:0pt,below:0pt,breakable:true,{
    context {let hh=measure(block(width:428pt,x)).height;x;if hh < min {v(min - hh)}}
  })
  let th(x)=table.header(repeat:true,..x)
  let tab(widths,labels,items,blank:1,manual:24pt)={
    set text(size:12pt)
    let dyn=if items.len()>0 {items}else{range(blank).map(i=>())}
    table(columns:widths,stroke:.55pt,inset:(x:4pt,y:3pt),align:center+horizon,
      th(labels.enumerate().map(((i,x))=>if i==0 {minrow(20pt,x)}else{x})),
      ..dyn.map(line=>range(labels.len()).map(i=>{
       let w=widths.at(i)-8pt
       if i==0 {minrow(manual,safe(at(line,i),w))}else{safe(at(line,i),w)}
      })).flatten(),
    )
  }
  set document(title:meta.title,author:a.map(name))
  set page(paper:"a4",margin:(top:104.9pt,bottom:99.2pt,left:79.35pt,right:73.7pt),footer:align(center,context text(font:latin-serif,size:9pt,str(here().page()))),footer-descent:49%)
  set text(font:zh-fangsong,size:12pt,lang:"zh",overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:10pt,spacing:10pt,justify:true)
  let cover(f)={
    v(37pt*f)
    pad(left:20pt,text(size:14pt)[申请书编号：#safe(p("application_no"),100pt)])
    v(52pt*f)
    align(center,text(font:zh-sans,size:24pt)[石家庄市哲学社会科学规划课题])
    v(46pt*f)
    align(center,text(font:zh-sans,size:28pt,tracking:5pt)[立项申请书])
    v(69pt*f)
    set text(size:16pt)
    for (k,x) in (([研 究 依 据],[依据课题指南 第 #fillin(d("guide_item"),45pt) 条]),([课 题 名 称],fillin(meta.title,295pt)),([项 目 负 责 人],fillin(name(lead),295pt)),([负责人所在单位],fillin(unit(lead),295pt)),([填 表 日 期],fillin(p("fill_date"),295pt))) {
      grid(columns:(142pt,1fr),align:(center,left),k,x)
      v(42pt*f)
    }
    align(center,text(size:14pt)[石家庄市哲学社会科学规划办公室])
  }
  context {
    let fit(l:0.0,r:1.0,n:9)={
      let m=(l+r)/2
      if n==0 {l}else if measure(block(width:442pt,cover(m))).height < 622pt {fit(l:m,r:r,n:n - 1)}else{fit(l:l,r:m,n:n - 1)}
    }
    cover(fit())
  }
  if not blind {
    pagebreak(weak:true)
    v(51pt)
    align(center,text(size:14pt)[石家庄市哲学社会科学规划办公室])
    v(29pt)
    set text(size:15pt)
    set par(leading:19pt,spacing:19pt,first-line-indent:2em)
    par[申请者承诺：]
    par[保证如实填写本表各项内容，如获准立项，以本表为有约束力的协议，遵守石家庄市哲学社会科学规划办公室的有关规定，认真开展研究工作，按时取得预期研究成果并按承诺结项。石家庄市哲学社会科学规划办公室有权使用本表所有数据和资料。]
    v(42pt)
    align(right,pad(right:65pt,[申请者（本人签字）：]))
    v(26pt)
    align(center,[年　月　日])
  }
  pagebreak(weak:true)
  align(center,text(font:zh-sans,size:22pt,tracking:5pt)[填表说明])
  v(20pt)
  text(weight:"bold",size:14pt)[注意：填表前请认真仔细阅读本说明]
  {
    set text(size:15pt)
    set par(leading:18pt,spacing:18pt,first-line-indent:1em)
    for x in (
      [1、请用计算机打印或用钢笔（毛笔）认真填写，报送原件1份，双面打印，左侧装订成册。],
      [2、依据条目：必须按照课题指南所列内容填写。],
      [3、项目负责人：为项目研究的实际负责人，只能填写一人。],
      [4、主要参加者：必须真正参加本项目的研究工作，不含项目负责人。],
      [5、项目管理部门：本单位具体负责项目管理的处（室）。],
      [6、行政职务：按科、副科级，处、副处级，市、副市级填写。],
      [7、项目负责人具有副处及以上职务（或副高及以上职称）者，不需要推荐人，有关推荐内容不填写；否则，需有两名具有副处及以上职务（或副高及以上职称）者推荐，并填写本表有关推荐内容。],
      [8、课题论证要另纸打印装订一式四份，随申请书一同上报。装订好的申请书中课题论证部分可以留白。],
    ) {par(x)}
  }
  align(right,[石家庄市哲学社会科学规划办公室])
  align(right,[联系电话：86686571])
  pagebreak(weak:true)
  h1([一、项目负责人及主要参加者基本情况])
  let profile=split(p("leader_profile"))
  let contact=split(p("leader_contact"))
  let referee=rows(p("referees"))
  let details=rows(p("members_detail"))
  table(columns:(75pt,78pt,41pt,47pt,36pt,40pt,58pt,67pt),stroke:.55pt,align:center+horizon,inset:4pt,
    minrow(30pt,[课题名称]),td(7,safe(meta.title,350pt)),
    minrow(29pt,[负责人姓名]),safe(name(lead),66pt),[性别],safe(at(profile,0),39pt),[民族],safe(at(profile,1),32pt),[出生日期],safe(at(profile,2),59pt),
    minrow(29pt,[专业职务]),safe(at(profile,3),66pt),td(2,[行政职务]),td(2,safe(at(profile,4),68pt)),[最后学历],safe(at(profile,5),58pt),
    minrow(29pt,[最后学位]),safe(at(profile,6),66pt),td(2,[研究专长]),td(4,safe(at(profile,7),190pt)),
    minrow(29pt,[所在单位]),td(3,safe(unit(lead),151pt)),td(2,[项目管理\ 部门及电话]),td(2,safe(at(contact,0),117pt)),
    minrow(29pt,[通讯地址]),td(3,safe(at(contact,1),151pt)),td(2,[项目负责人联系电话　手机：]),td(2,safe(at(contact,3),117pt)),
    minrow(29pt,[邮政编码]),td(3,safe(at(contact,2),151pt)),td(2,[办公：]),td(2,safe(at(contact,4),117pt)),
  )
  let mem=if a.len()>1 {a.slice(1).enumerate().map(((i,x))=>{
    let vals=details.at(i,default:())
    (name(x),..range(6).map(j=>at(vals,j)),unit(x))
  })}else{()}
  set text(size:12pt)
  let memrows=mem+range(calc.max(0,6 - mem.len())).map(i=>())
  let mw=(26pt,51pt,32pt,54pt,58pt,61pt,31pt,33pt,96pt)
  let ml=([主],[姓名],[性别],text(size:10.5pt)[出生年月],[专业职务],[研究专长],[学位],[学历],[工作单位])
  table(columns:mw,stroke:.55pt,align:center+horizon,inset:3pt,
    table.header(repeat:true,..ml),
    ..memrows.enumerate().map(((i,line))=>(
      minrow(22pt,("要","参","加","者").at(i,default:"")),
      ..range(8).map(j=>safe(at(line,j),mw.at(j+1)-6pt)),
    )).flatten(),
  )
  table(columns:(116pt,75pt,63pt,52pt,62pt,74pt),stroke:.55pt,align:center+horizon,inset:4pt,
    ..range(2).map(i=>{
      let rec=referee.at(i,default:())
      (minrow(24pt,if i==0 {[第一推荐人姓名]}else{[第二推荐人姓名]}),safe(at(rec,0),72pt),[专业职务],safe(at(rec,1),44pt),[工作单位],safe(at(rec,3),64pt))
    }).flatten(),
    minrow(24pt,[最终成果形式]),td(2,safe(d("result_type"),135pt)),[备注],td(2,safe(p("note"),104pt)),
    minrow(24pt,[预计完成时间]),td(5,safe(d("completion"),301pt)),
  )
  pagebreak(weak:true)
  h1([二、项目负责人和课题组成员近期取得的与本课题有关的研究成果])
  tab((144pt,50pt,61pt,119pt,68pt),([成果名称],[著作者],[成果形式],[发表刊物或出版单位],[发表时间]),rows(p("prior_outputs")),blank:8,manual:21pt)
  h1([三、项目负责人已完成的研究项目])
  tab((144pt,64pt,64pt,72pt,98pt),([项目名称],[项目类别],[结项时间],[批准单位],[资助金额（万元）]),rows(p("completed_projects")),blank:5,manual:35pt)
  pagebreak(weak:true)
  h1([四、课题论证])
  block(sticky:true,below:8pt,[课题名称：#safe(meta.title,345pt)])
  grid(columns:(1fr,1fr),inset:(bottom:8pt),[成果形式：#safe(d("result_type"),141pt)],[完成时间：#safe(d("completion"),136pt)])
  frame(420pt,{
    text(size:10.5pt)[1、选题：本课题研究的基本思路、国内外研究现状述评；选题的意义。2、内容：本课题研究的基本方法；主要观点。3、预期价值：本课题理论创新程度或实际应用价值。4、研究基础：课题负责人已有相关成果；主要参考文献（两类限填15项）。（请分4部分逐项填写，限3000字以内。）]
    ss("body")
    if (slots.at("bibliography",default:none) not in (none,[],[ ])){render-bib(slots.bibliography)}
  })
  text(size:10.5pt)[注：设计论证内容不得有体现姓名、单位、课题组成员等说明申报者身份的字句。]
  h1([五、项目实施和完成条件])
  frame(390pt,{[负责人的研究水平，组织能力和时间保证；参加者的研究水平和时间保证；资料设备；科研手段；项目分工。];if not blind {ss("conditions")}})
  h1([六、预期研究成果])
  let out-tab(widths,head,rows,n,gate)={
    let vals=rows+range(calc.max(0,n - rows.len())).map(i=>())
    table(columns:widths,stroke:.55pt,align:center+horizon,inset:3pt,
      table.header(repeat:true,gate.at(0),..head),
      ..vals.enumerate().map(((i,r))=>(
        minrow(30pt,if i+1 < gate.len(){gate.at(i+1)}),
        ..range(5).map(j=>safe(at(r,j),widths.at(j+1)-6pt)),
      )).flatten(),
    )
  }
  out-tab((23pt,37pt,111pt,120pt,75pt,76pt),([序号],[研究阶段（起止时间）],[阶段成果名称],[成果形式],[承担人]),rows(p("stage_outputs")),5,([主],[要],[阶段],[性成],text(size:9pt)[果限报],[5项]))
  out-tab((23pt,70pt,125pt,82pt,57pt,85pt),([完成时间],[最终成果名称],[成果形式],[预计字数],[参加人]),rows(p("final_outputs")),2,([最终],[研究],[成果]))
  if not blind {
    pagebreak(weak:true)
    h1([七、经费预算])
    frame(430pt,{
      [（包括资料费、调研差旅费、小型会议费、印刷费等费用）]
      ss("budget")
      v(95pt)
      [经费总预算及要说明的问题：#safe(d("total_budget"),239pt)]
      v(81pt)
      [其他经费来源情况：#safe(d("other_budget"),265pt)]
      v(122pt)
      align(right,pad(right:62pt,[经费管理单位（盖章）：]))
    })
    pagebreak(weak:true)
    h1([八、推荐人意见])
    frame(496pt,{
      [不具有副高级及以上专业技术职务或副处级及以上职务的项目负责人，须由两名具有副高级及以上专业技术职务或副处级及以上职务的人推荐。推荐人须认真负责地介绍项目负责人和参加者的专业水平、科研能力、科研态度和科研条件，并说明该项目取得预期成果的可能性。]
      for i in range(2) {
        let rec=referee.at(i,default:())
        v(118pt)
        grid(columns:(1fr,1fr),row-gutter:8pt,
          [#(if i==0 {[第一]}else{[第二]})推荐人姓名：#safe(at(rec,0),115pt)],
          [专业技术职务：#safe(at(rec,1),110pt)],[研究专长：#safe(at(rec,2),122pt)],[工作单位：#safe(at(rec,3),113pt)],
        )
      }
    })
    pagebreak(weak:true)
    h1([九、项目负责人所在单位审核意见])
    frame(490pt,{
      v(39pt)
      par[1、申请书所填写的内容是否属实；]
      par[2、申请者的政治素质与业务水平是否适于承担本项目的研究；]
      par[3、主管单位能否提供完成本项目所需时间和其他必要条件；]
      par[4、单位财务部门能否承担本项目的经费管理。]
      v(123pt)
      align(center,[单位科研管理部门公章　　　　 单 位 公 章])
      v(25pt)
      align(center,[年　月　日　　　　　 单位负责人签章：])
      v(22pt)
      align(right,pad(right:72pt,[年　月　日]))
    })
  }
}
