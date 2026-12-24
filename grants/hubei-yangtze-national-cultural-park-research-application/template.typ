#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let anon=meta.is_blind
  let fields(k)={let x=meta.at(k,default:"");if x==none {""} else {x}}
  let p(k)=if anon {""} else {fields(k)}
  let split(t)=t.replace("｜","|").split("|")
  let field(k,i)=split(p(k)).at(i,default:"")
  let rr(k)=fields(k).split("\n").filter(t=>t!="").map(split)
  let vrow(r,i)=r.at(i,default:"")
  let people=if anon {()} else {meta.authors}
  let head-author=people.at(0,default:(:))
  let lead=head-author.at("name",default:"")
  let member=if people.len()>1 {people.slice(1)} else {()}
  let body(k)=slots.at(k,default:[])
  let heading(t)=block(width:100%,above:0pt,below:11pt,sticky:true,text(font:zh-sans,size:15pt,t))
  let ctr(t,s:18pt,b:false,f:zh-sans)=block(width:100%,above:0pt,below:0pt,align(center,text(font:f,size:s,weight:if b {"bold"} else {"regular"},t)))
  let edge=.65pt
  let br()=pagebreak(weak:true)
  let wrap(s,w)=context {
    for m in (if s==none {""} else {s}).matches(regex("[!-~]+|[^!-~]+")) {
      let a=m.text
      if a.match(regex("^[!-~]+$"))==none or measure(text(a)).width <= w {text(a)} else {
        let b=""
        for ch in a.clusters() {
          if b!="" and measure(text(b+ch)).width > w {text(b);linebreak();b=ch} else {b+=ch}
        }
        text(b)
      }
    }
  }
  let frame(t,h,min-width:453.6pt,hold:false)=context {
    let ht=measure(block(width:min-width - 11pt,t)).height
    block(width:min-width,inset:5.5pt,above:0pt,below:0pt,stroke:edge,breakable:not hold,
      {t;if ht < h - 11pt {v(h - 11pt - ht)}})
  }
  let cell(t,h)=grid(columns:(0pt,1fr),align:center+horizon,box(height:h),t)
  let amt=get=>p(get)
  let date=[　　年　　月　　日]
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:70.9pt,y:72pt),header:none,footer:none)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:4.5pt,spacing:4.5pt,justify:false)
  let cover(f)={
    text(font:zh-sans,size:16pt)[附件　2];v(6pt*f)
    pad(left:10.9pt,block(above:0pt,below:0pt,table(columns:(47.2pt,93.4pt),inset:(x:3pt,y:3pt),stroke:edge,align:center+horizon,
      text(size:14pt)[年度],text(size:14pt)[2026 年],text(size:14pt)[编号],text(size:14pt,wrap(p("code"),84pt)))))
    v(61pt*f);ctr([2026 年度长江国家文化公园],s:22pt,b:true,f:zh-serif)
    v(13pt*f);ctr([研究课题立项申报书],s:22pt,b:true,f:zh-serif)
    v(47pt*f)
    pad(left:42pt,{
      set text(size:16pt)
      for (a,b) in (([项　目　类　别],fields("kind")),([项　目　名　称],meta.title),([项 目 负 责 人],lead),
        ([负责人所在单位],p("unit")),([填　表　日　期],p("form_date"))) {
        grid(columns:(114pt,193pt),align:left+bottom,a,block(width:100%,height:auto,above:0pt,below:0pt,stroke:(bottom:.55pt),{wrap(b,185pt);box(height:15pt)}));v(23pt*f)
      }
    })
    v(162pt*f);ctr([湖北省国家文化公园建设工作领导小组办公室],s:16pt,f:zh-serif)
    v(10pt*f);ctr([2026 年 11 月],s:14pt)
  }
  context {
    let fit(l:0.0,r:1.0,n:9)={
      let m=(l+r)/2
      if n==0 {l} else if measure(block(width:453.5pt,cover(m))).height < 684pt {fit(l:m,r:r,n:n - 1)} else {fit(l:l,r:m,n:n - 1)}
    }
    cover(fit())
  }
  if not anon {
    br()
    {
      set text(size:14pt);set par(leading:9pt,spacing:9pt,first-line-indent:21pt)
      block(width:100%,above:0pt,below:8pt,[申请人承诺：])
      [我承诺对本人填写的各项内容的真实性负责，保证没有知识产权争议。如获准立项，我承诺以本申请书为有法律约束力的协议，遵守相关规定，按计划认真开展研究工作，取得预期研究成果。湖北省国家文化公园建设工作领导小组办公室有权使用本表所有数据和资料。若填报失实，违反规定，本人将承担全部责任。]
      v(42pt);align(right)[申请人（签字）：　　　　　　　　　]
      v(24pt);align(right)[#date　　]
    }
  }
  if anon {br()};v(if anon {22pt} else {42pt});ctr([课 题 申 报 说 明],s:18pt,b:true);v(20pt)
  {
    set text(size:14pt);set par(leading:9pt,spacing:9pt,first-line-indent:21pt)
    [一、填写前请先认真阅读项目申报通知，用计算机认真如实填写];parbreak()
    [二、本申请书一式 8 份（其中课题申请书 2 份，课题论证活页 6 份），寄送至湖北省国家文化公园专家咨询委员会秘书处（湖北省艺术研究院），并用 E-mail 将 Word 或 WPS 格式电子版文件同时发出。]
    for p in ([联系方式：],[通讯地址：湖北省武汉市洪山区雄楚大道 488 号],[邮政编码：430073],[联系电话：027-87181765　15926413143],[联系人：易莲红],[报送邮箱：#text("jcwlzk@126.com")]) {linebreak();h(21pt);p}
  }
  br();heading([一、信息表])
  let person=if anon {()} else {split(p("lead"))}
  let first = (
    ([(课题名称)],wrap(meta.title,349pt)),
    ([主题词],wrap(fields("keywords"),349pt)),
    ([工作单位],wrap(p("unit"),349pt)),
    ([单位科研管理部门],wrap(p("admin"),349pt)),
    ([通讯地址],wrap(p("address"),349pt)),
  )
  let outbox(t)=pad(left:-5.4pt,block(width:459pt,above:0pt,below:0pt,t))
  outbox(table(columns:(104.4pt,354.6pt),stroke:edge,inset:3pt,align:center+horizon,
    cell([课题名称],28.85pt),first.at(0).at(1),cell([主题词],28.85pt),first.at(1).at(1)))
  outbox(table(columns:(69.2pt,71.2pt,53.9pt,63.6pt,36.5pt,53.4pt,111.2pt),stroke:edge,inset:3pt,align:center+horizon,
    cell([负责人姓名],28.85pt),wrap(lead,63pt),[性别],wrap(vrow(person,0),54pt),[民族],wrap(vrow(person,1),44pt),[出生日期　#(if vrow(person,2)=="" {[年　月　日]} else {wrap(vrow(person,2),56pt)})],
    cell([行政职务],28.85pt),wrap(vrow(person,3),64pt),[专业职称],table.cell(colspan:2,wrap(vrow(person,4),93pt)),[研究专长],wrap(vrow(person,5),103pt),
    cell([最后学历],28.85pt),wrap(vrow(person,6),64pt),[最后学位],table.cell(colspan:2,wrap(vrow(person,7),93pt)),[手机号码],wrap(vrow(person,8),103pt)))
  outbox(table(columns:(104.4pt,354.6pt),stroke:edge,inset:3pt,align:center+horizon,
    ..first.slice(2).map(((k,v))=>(cell(k,28.85pt),v)).flatten()))
  let lines=rr("members")
  let cols=(24pt,45.2pt,35.2pt,64pt,56.7pt,63.7pt,99.3pt,70.9pt)
  outbox(table(columns:cols,stroke:edge,inset:3pt,align:center+horizon,
    ..(if calc.max(member.len(),lines.len()) <= 8 {(table.cell(rowspan:9,[主#linebreak()要#linebreak()参#linebreak()加#linebreak()者]),cell([姓　名],25.35pt),[性别],[职务/职称],[学历/学位],[研究专长],[工作单位],[承担任务])}
      else {(table.header(repeat:true,[主要参加者],cell([姓　名],25.35pt),[性别],[职务/职称],[学历/学位],[研究专长],[工作单位],[承担任务]),)}),
    ..range(calc.max(8,member.len(),lines.len())).map(i=>{
      let x=lines.at(i,default:());let mm=member.at(i,default:(:))
      (..(if calc.max(member.len(),lines.len()) <= 8 {()} else {([],)}),cell(wrap(mm.at("name",default:""),38pt),25.35pt),
        ..range(6).map(j=>wrap(if anon and j < 5 {""} else {vrow(x,j)},cols.at(j+2) - 7pt)))
    }).flatten()))
  outbox(table(columns:(123pt,108pt,80.3pt,147.7pt),stroke:edge,inset:3pt,align:center+horizon,
    cell([预期成果],28.85pt),wrap(fields("expected"),101pt),[字数],[#wrap(fields("length"),87pt)　千字],
    cell([申请经费#linebreak()（单位：万元）],29.4pt),wrap(amt("request"),101pt),[预计完成时间],if fields("completion")=="" {date} else {wrap(fields("completion"),138pt)}))
  br();heading([二、课题论证]);v(25pt)
  frame({
    [填写提示（限 4000 字以内）：];parbreak()
    [1.本课题选题目的、意义和价值；2.结合长江文化保护传承弘扬和长江国家文化公园（湖北段）建设开展课题研究的必要性和紧迫性；3.课题研究的主要内容和重点难点；4.课题研究的主要方法和研究资料来源；5.课题的调研方案设计；6.主要观点与创新之处；7.课题负责人近年来的前期相关研究成果和主要参考文献（两类限填 10 项）。]
    v(12pt);body("body")
    if slots.bibliography not in (none,[]) {render-bib(slots.bibliography)}
  },627.7pt)
  br();v(30pt);heading([三、完成项目研究及成果转化的条件和保证])
  frame({
    [负责人和主要成员曾完成的重要研究课题；与本课题相关的研究成果；研究成果的社会评价（引用、转载、获奖及被采纳情况）；完成本课题研究和成果转化的时间保证，行业实践基础及科研条件等。]
    v(10pt);body("conditions")
  },304.3pt)
  v(6pt);heading([四、预期研究成果])
  let result(k,heads,ws,n,rh,label,blank-height:none)={
    let x=rr(k);let compact=x.len() <= n;let nn=calc.max(n,x.len())
    block(width:100%,above:0pt,below:0pt,table(columns:ws,stroke:edge,inset:3pt,align:center+horizon,
      ..(if compact {(table.cell(rowspan:nn+1,label),cell([序号],if blank-height==none {rh - 6pt} else {37.5pt}),..heads)}
        else {(table.header(repeat:true,[],cell([序号],rh - 6pt),..heads),)}),
      ..range(nn).map(i=>{
        let y=x.at(i,default:())
        (..(if compact {()} else {(if i==0 {label} else {[]},)}),cell(if i < x.len() {str(i+1)} else {[]},
          if blank-height!=none and x.len()==0 {blank-height - 6pt} else {rh - 6pt}),
          ..range(heads.len()).map(j=>wrap(if anon and j==heads.len()-1 {""} else {vrow(y,j)},ws.at(j+2) - 7pt)))
      }).flatten()))
  }
  result("stage",([研究阶段#linebreak()（起止时间）],[阶　段　成　果　名　称],[成果形式],[承担人]),(26.9pt,36pt,81pt,196.2pt,56.8pt,56.7pt),3,37.9pt,[阶#linebreak()段#linebreak()性#linebreak()成#linebreak()果])
  result("results",([完成时间],[最终成果名称],[成果形式],[预计字数],[参加人]),(26.9pt,36pt,41.4pt,129.4pt,106.4pt,56.8pt,56.7pt),1,32.85pt,[最#linebreak()终#linebreak()研#linebreak()究#linebreak()成#linebreak()果],blank-height:98.5pt)
  br();v(30pt);heading([五、经费预算])
  let budget=if anon {()} else {rr("budget")}
  let budgets=range(calc.max(3,calc.ceil(budget.len()/2)))
  table(columns:(35.4pt,113.4pt,78pt,35.4pt,103.8pt,87.6pt),stroke:edge,inset:3pt,align:center+horizon,
    table.header(repeat:true,cell([序号],20.8pt),[经费开支项目],[金额（元）],[序号],[经费开支项目],[金额（元）]),
    ..budgets.map(i=>{
      let j=i+budgets.len();let x=budget.at(i,default:());let y=budget.at(j,default:());
      (cell(str(i+1),20.8pt),wrap(vrow(x,0),105pt),wrap(vrow(x,1),69pt),
        str(j+1),wrap(vrow(y,0),95pt),wrap(vrow(y,1),79pt))
    }).flatten(),
    table.cell(colspan:2,cell([合　计],20.8pt)),table.cell(colspan:4,wrap(amt("total"),289pt)))
  if not anon {
    v(9pt);heading([六、课题负责人所在单位审核意见])
    frame({
      [经审核，申请书所填写的内容属实，项目负责人和项目组成员的政治素质、业务素质能够胜任本项目的研究工作。本单位能够提供完成本项目所需的时间和条件，同意承担本项目的管理任务和信誉保证。]
      v(46pt);align(right)[单 位 公 章#linebreak()单位负责人签名：#linebreak()#date]
    },143.2pt,hold:true)
    v(9pt);heading([七、专家评审组审定意见])
    frame({v(88pt);align(center)[评审组组长（签字）：　　　　　　#linebreak()2026 年　　月　　日]},139.9pt,hold:true)
    v(9pt);heading([八、湖北省国家文化公园建设工作领导小组办公室意见])
    frame({v(62pt);align(center)[单 位（公章）　　 　　　#linebreak()2026 年　　月　　日]},112.7pt,hold:true)
  }
  body("appendix")
}
