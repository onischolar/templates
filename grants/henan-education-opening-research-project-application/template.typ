#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let get(k)={let s=meta.at(k,default:"");if s==none {""} else {s}}
  let pv(k)=if blind {""} else {get(k)}
  let split(s)=s.replace("｜","|").split("|")
  let at(s,i)=s.at(i,default:"")
  let parse(s)=s.split("\n").filter(s=>s!="").map(split)
  let team=if blind {()} else {meta.authors}
  let lead=team.at(0,default:(:))
  let members=team.slice(calc.min(team.len(),1))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let unit=if pv("unit")=="" {aff(lead)} else {pv("unit")}
  let kind=(funded:"资助项目",guided:"指导项目").at(get("kind"),default:"")
  let br()=pagebreak(weak:true)
  let lc(h,z)=grid(columns:(0pt,1fr),align:center+horizon,box(height:h),z)
  let hd(z)=block(above:0pt,below:4pt,text(font:zh-sans,size:14pt,z))
  let td(n,z)=table.cell(colspan:n,z)
  let w(s,width)=context {
    for y in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=y.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width<=width {text(t)}
      else {let a="";for c in t.clusters(){if a!="" and measure(text(a+c)).width>width {text(a);linebreak();a=c}else{a+=c}};text(a)}
    }
  }
  set document(title:meta.title,author:team.map(a=>a.name))
  set text(font:zh-serif,lang:"zh",size:12pt,overhang:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt)
  set page(paper:"a4",margin:(left:71pt,right:71pt,top:72pt,bottom:62pt),footer:context {
    let x=counter(page).get().first()
    let y=text(font:latin-serif,size:12pt)[— #x —]
    if x==1 {align(right,move(dy:-36pt,y))} else if calc.odd(x) {pad(right:19pt,align(right,move(dy:-5pt,y)))} else {pad(left:19pt,move(dy:-5pt,y))}
  })
  let cv(f)={
    v(35pt*f);text(font:zh-sans,size:16pt)[附件 1];v(89pt*f)
    align(center,{set text(font:zh-serif,size:24pt,weight:"bold");set par(leading:39pt,spacing:39pt);text(tracking:-.85pt)[2027 年河南省教育对外开放研究课题];linebreak();text(tracking:1.5pt)[立 项 申 请 书]})
    v(70pt*f)
    pad(left:81pt,right:61pt,{
      set text(font:zh-fangsong,size:16pt)
      for (label,s) in (([项目类别：],kind),([课题名称：],meta.title),([项目负责人：],lead.at("name",default:"")),([申请单位：],unit),([填报日期：],pv("submit"))) {
        grid(columns:(103pt,1fr),align:left+bottom,label,block(width:100%,above:0pt,below:0pt,if s=="" {box(height:16pt)} else {w(s,171pt)}));v(40pt*f)
      }
    })
    v(30pt*f)
    align(center,text(font:zh-kai,size:16pt)[河南省教育厅制#linebreak()2026 年 9 月])
  }
  context {
    let s=calc.max(0pt,measure(block(width:170pt,text(size:16pt,meta.title))).height - 16pt)+calc.max(0pt,measure(block(width:170pt,text(size:16pt,unit))).height - 16pt)
    let fit(l:0.0,h:1.0,n:9)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:453pt,cv(f))).height < 705pt - calc.min(116pt,s) {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cv(fit())
  }
  br()
  align(center,text(font:zh-serif,weight:"bold",size:22pt)[填 表 说 明]);v(18pt)
  pad(left:22pt,right:20pt,{
    set text(font:zh-fangsong,size:16pt);set par(leading:11pt,spacing:11pt)
    [一、填写《申请书》前，请认真阅读通知和本说明。];parbreak()
    [二、“项目负责人”为从事项目实际研究工作并真正承担和负责组织项目实施人员，只填写一人。];parbreak()
    [三、“项目组成员”不超过 7 人（含项目负责人），并需本人签字。];parbreak()
    [四、课题名称的表述应科学、严谨、规范、简明，一般不需要副标题。];parbreak()
    [五、经费预算参照开支范围内容填报。];parbreak()
    [六、本申请书请用 A3 纸双面印制，中缝装订成册。]
  })
  br();hd([一、项目基本情况]);table(columns:(78pt,145pt,83pt,147pt),inset:5pt,stroke:.65pt,align:center+horizon,
    lc(27pt,[课题名称]),td(3,w(meta.title,360pt)),
    lc(26pt,[主题词]),td(3,w(get("keywords"),360pt)),
    lc(38pt,[预期成果形式]),td(3,w(get("outcomes"),360pt)),
    lc(36pt,[经费预算（万元）]),w(pv("budget"),134pt),[预计完成时间],w(get("due"),135pt))
  v(12pt);hd([二、项目负责人基本情况])
  let q=split(pv("lead_info"))
  let c=(72pt,79pt,71pt,80pt,72pt,79pt)
  let field(a,b)=w(at(q,a),b)
  table(columns:c,inset:4pt,stroke:.65pt,align:center+horizon,
    lc(25pt,[姓 名]),w(lead.at("name",default:""),70pt),[性 别],field(0,71pt),[民 族],field(1,70pt),
    lc(21pt,[出生日期]),field(2,70pt),[职 务],field(3,71pt),[职 称],field(4,70pt),
    lc(25pt,[工作单位]),td(5,w(aff(lead),365pt)),
    lc(25pt,[最后学历]),field(5,70pt),[最后学位],field(6,71pt),[研究领域],field(7,70pt),
    lc(25pt,[办公电话]),field(8,70pt),[移动电话],field(9,71pt),[电子邮箱],field(10,70pt))
  let record(k,s,d,cols,num)={
    let data=parse(pv(k))
    table(columns:cols,stroke:.65pt,inset:4pt,align:center+horizon,
      table.header(repeat:true,if s==[] {td(cols.len(),[])} else {td(cols.len(),lc(21pt,s))},..d.map(x=>lc(28pt,x))),
      ..range(if data.len()==0 {num} else {data.len()}).map(i=>{
        let v=data.at(i,default:());cols.enumerate().map(((j,b))=>table.cell(breakable:false,if j==0 {lc(21pt,w(at(v,j),b - 9pt))} else {w(at(v,j),b - 9pt)}))
      }).flatten())
  }
  if not blind {
    record("past_projects",[近年来承担研究项目情况及完成情况],([项目来源],[项目名称],[项目起止时间],[是否完成]),(73pt,196pt,125pt,59pt),3)
    record("past_outputs",[近年来研究成果情况],([成果名称],[出版社/刊物名称/采用机关名称],[成果形式],[出版/发表期号/采用时间]),(144pt,132pt,81pt,96pt),6)
  }
  if not blind {
    v(10pt);hd([三、项目组成员基本情况])
    let a=parse(pv("team_info"))
    let dims=(43pt,37pt,52pt,61pt,56pt,73pt,76pt,55pt)
    table(columns:dims,inset:4pt,stroke:.65pt,align:center+horizon,
      table.header(repeat:true,..([姓名],[国籍],[出生年月],[专业/职称],[学位],[研究领域],[工作单位],[本人签字]).map(x=>lc(47pt,x))),
      ..range(if members.len()==0 {6} else {members.len()}).map(i=>{
        let k=members.at(i,default:(:));let q=a.at(i,default:())
        let m=(k.at("name",default:""),at(q,0),at(q,1),(at(q,2),at(q,5)).filter(x=>x!="").join("／"),at(q,3),at(q,4),aff(k),"")
        m.enumerate().map(((j,s))=>table.cell(breakable:false,if j==0 {lc(25pt,w(s,dims.at(j) - 8pt))} else {w(s,dims.at(j) - 8pt)}))
      }).flatten())
  }
  let area(h,p,z,min,note)={
    br();hd(h)
    block(width:453pt,stroke:.65pt,inset:6pt,above:0pt,below:0pt,breakable:true,context {
      let c=if measure(block(width:441pt,z)).height < 1pt {p} else {z}
      c;let s=measure(block(width:441pt,c)).height;if s < min {v(min - s)}
    })
    v(9pt);text(font:zh-kai,size:12pt,note)
  }
  let body={slots.at("body",default:[]);if slots.bibliography not in (none,[],[ ]) {render-bib(slots.bibliography)}}
  area([四、课题论证],[1．本课题研究现状述评，选题的价值和意义。2．本课题研究的总体框架、主要内容、基本观点和预期目标。3.本课题的研究思路、研究方法。4.本课题研究的重点难点和创新之处。5.本课题研究的预期成果、前期相关研究成果和主要参考文献。6.本课题的研究进度和任务分工。（限 5000 字以内）],body,514pt,[说明：前期相关研究成果中的成果名称、成果形式（如论文、专著、研究报告等）、成果数量要与《论证活页》相同，活页中不能填写的成果、作者、发表刊物或出版社名称、发表或出版时间等信息要在本表中加以注明。与本课题研究无关的成果、主持或参加的各类项目不能作为前期成果填写；课题负责人和成员的成果要分开填写，合作者注明作者排序。课题负责人的成果不列入参考文献。])
  if not blind {
    area([五、完成课题研究的条件和保障],[1.项目负责人在相关研究领域的学术积累和贡献。2.项目负责人和项目组成员前期相关研究成果及社会评价（引用、转载、获奖及被采纳情况）。3.完成本课题研究的时间保证、资料设备等科研条件。],slots.at("conditions",default:[]),508pt,[说明：1.承担项目情况，纵向课题填报厅级及以上项目，横向课题填报经费超过 2 万元以上项目。2.成果名称后须注明“第 X 作者”“独著”“主编”等字样，公开发表的成果须注明出版社及出版时间、刊名及刊期；内部研究报告须注明报送单位及时间；引用、转载须注明引征著作或刊名、刊期；获奖情况填报厅级及以上奖励；被采纳情况填“完全采纳”或“部分采纳”。])
    br()
    hd([六、经费预算])
    let r=parse(pv("direct"))
    table(columns:(68pt,32pt,96pt,76pt,181pt),inset:4pt,stroke:.65pt,align:center+horizon,
      [类别],[序号],[经费开支科目],lc(37pt,[金额#linebreak()（万元）]),[开支细目],
      table.cell(rowspan:7,[直接费用]),
      ..("资料费","数据采集费","调研费","专家咨询费","劳务费","印刷出版费","其他支出").enumerate().map(((i,l))=>{
        let v=r.at(i,default:());(lc(18pt,str(i+1)),l,w(at(v,0),67pt),w(at(v,1),171pt))
      }).flatten(),
      [间接费用],td(2,[#w(pv("indirect"),78pt)（万元）]),[合计],[#w(pv("total"),132pt)（万元）])
    v(7pt);text(font:zh-kai,size:12pt)[说明：经费预算参照《国家社会科学基金项目资金管理办法》（财教〔2021〕237 号）以及所在单位科研经费管理办法有关规定编制。]
    v(12pt);hd([七、项目负责人承诺])
    block(width:453pt,stroke:.65pt,inset:7pt,above:0pt,below:0pt,breakable:false,{
      [我保证本表所填内容属实，没有知识产权争议。如获立项，我将遵守相关规定，按计划认真开展研究工作，取得预期研究成果。]
      v(41pt);align(right)[项目负责人签名：　　　　　　　#linebreak()年　　月　　日　　　　　　]
    })
    v(10pt);hd([八、申请单位审核意见])
    block(width:453pt,stroke:.65pt,inset:7pt,above:0pt,below:0pt,breakable:false,{
      [申请书所填写的内容属实；该课题负责人及参加者适合承担本课题的研究工作；本单位能提供完成本课题所需的时间和条件；本单位同意承担本项目的管理任务和信誉保证。]
      v(50pt);align(center)[负责人签章#linebreak()单位公章#linebreak()年　　月　　日]
    })
  }
}
