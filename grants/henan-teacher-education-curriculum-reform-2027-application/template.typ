#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:12pt)
  let blind=meta.is_blind
  let get(k)={let x=meta.at(k,default:"");if x==none {""} else {x}}
  let pv(k)=if blind {""} else {get(k)}
  let split(s)=s.replace("｜","|").split("|")
  let nth(r,i)=r.at(i,default:"")
  let val(k,i)=nth(split(pv(k)),i)
  let list(k)=pv(k).split("\n").filter(s=>s!="").map(split)
  let people=if blind {()} else {meta.authors}
  let lead=people.at(0,default:(:))
  let leader=lead.at("name",default:"")
  let team=if people.len()>1 {people.slice(1)} else {()}
  let institution(a)=a.at("affiliation_list",default:()).map(x=>x.name).join("；")
  let school=if pv("school")=="" {institution(lead)} else {pv("school")}
  let title=meta.title
  let kind=(key:"重点项目",normal:"一般项目").at(get("kind"),default:"")
  let br()=pagebreak(weak:true)
  let dual(a,b)=a+" / "+b
  let date(s)=if s=="" {"年　月　至　年　月"} else {s}
  let h1(q)=text(font:zh-sans,size:15pt,q)
  let lo(k,z)=grid(columns:(0pt,1fr),align:center+horizon,box(height:k),z)
  let frame(z)=block(width:100%,above:0pt,below:0pt,inset:5pt,stroke:.55pt,z)
  let gap(k,z)=context {let h=measure(block(width:410pt,z)).height;if h < k {block(height:k - h)}}
  set document(title:title,author:people.map(a=>a.name))
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt,overhang:false,lang:"zh")
  set par(leading:10pt,spacing:10pt)
  set page(paper:"a4",margin:(left:82.2pt,right:79.4pt,top:99.25pt,bottom:82.2pt),header:none,footer:pad(top:-25.55pt,align(right,text(size:14pt,context [— #counter(page).display("1") —]))))
  show footnote.entry: it=>pad(bottom:12pt,it)
  let w(s,width)=context {
    for q in (if s==none {""} else {s}).matches(regex("[!-~]+|[^!-~]+")) {
      let a=q.text
      if a.match(regex("^[!-~]+$"))==none or measure(text(a)).width <= width {text(a)} else {
        let run=""
        for x in a.clusters() {if run!="" and measure(text(run+x)).width > width {text(run);linebreak();run=x} else {run+=x}}
        text(run)
      }
    }
  }
  let cv(f)={
    v(58pt*f);align(center,text(font:zh-serif,size:22pt,weight:"bold")[河南省教师教育课程改革课题研究项目]);v(8.5pt*f)
    align(center,text(font:zh-serif,size:22pt,weight:"bold")[立 项 申 请 书]);v(87pt*f)
    pad(left:22pt,right:50pt,{set text(size:14pt,font:zh-sans)
      for (lab,vv) in (([项目类别：],kind),([项目名称：],title),([项目主持人：],leader),([项目成员：],team.map(a=>a.name).join("、")),([申请单位（盖#linebreak()章）：],school)) {
        grid(columns:(125pt,1fr),align:(right+horizon,left+horizon),align(right,block(inset:(x:3pt),lab)),w(vv,242pt));v(27pt*f)
      }
    })
    v(53pt*f);align(center,text(font:zh-kai,size:16pt)[河南省教育厅制]);v(18pt*f);align(center,text(font:zh-kai,size:16pt)[2025 年 09 月])
  }
  context {
    let fit(l:0.0,h:1.0,n:10)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:433pt,cv(f))).height < 650pt {fit(l:f,h:h,n:n - 1)} else {fit(l:l,h:f,n:n - 1)}}
    cv(fit())
  }
  br()
  set page(footer:pad(top:-25.55pt,context align(if calc.odd(counter(page).get().first()) {right} else {left},text(size:14pt)[— #counter(page).display("1") —])))
  {
    set text(font:zh-fangsong,size:14pt);set par(leading:15.35pt,spacing:15.35pt,first-line-indent:30pt)
    v(63pt);align(center,text(font:zh-serif,size:22pt,weight:"bold")[填报事宜说明]);v(57pt)
    [《河南省教师教育课程改革课题研究项目立项申请书》是立项申请、评审、批准的主要依据，必须严格按规定的格式、栏目及所列标题如实、全面填写。];parbreak()
    [1．项目类别：只能填写“重点项目”或“一般项目”。];parbreak()
    [2．项目名称：应准确、简明地反映出项目的主要内容和特征，字数（含符号）不超过35个汉字。];parbreak()
    [3．《申请书》有关要求：];parbreak()
    [（1）《申请书》可用原件按 1:1 比例复印（去掉“附件2”字样）。纸张一律用 A4 纸，竖装，两面印刷。文字及图表应限定在高245毫米、宽170毫米的规格内排印，左边为装订边，宽度不小于25毫米，正文内容所用字型应不小于5号字。];parbreak()
    [（2）《申请书》要求用中文和使用钢笔（或毛笔）填写，也可填好后复印或用计算机录入后一并打印，但不得以剪贴代填。需签字、盖章处打印或复印无效。表中各项目均不要另附纸。];parbreak()
    [（3）《申请书》指定附件备齐后应合装成册，以便于评审时阅读。其规格大小应与推荐书一致，但不要和《申请书》正文表格装订在一起；首页应为附件目录，不要加其他封面。];parbreak()
    [上报材料要用厚牛皮纸袋装好。每袋限装一项成果的材料，并将《申请书》封面（复印件）和袋内材料明细表分别贴于袋的两面。];parbreak()
    [4．所有推荐材料不再退还，请自行留底。]
  }
  v(12pt);h1([一、简表]);v(7pt)
  {
    set par(leading:4pt,spacing:4pt)
    table(columns:(32pt,68.5pt,49pt,11pt,4pt,28pt,66.5pt,12.5pt,37pt,23pt,27.5pt,9pt,38pt,33.5pt),stroke:.55pt,inset:3pt,align:center+horizon,
table.cell(x:0,y:0,colspan:1,rowspan:2,text("项\n目\n简\n况")), table.cell(x:1,y:0,colspan:1,rowspan:1,lo(42pt,text("项目名称"))),
table.cell(x:2,y:0,colspan:12,rowspan:1,w(title,333pt)), table.cell(x:1,y:1,colspan:1,rowspan:1,lo(20pt,text("起止年月"))),
table.cell(x:2,y:1,colspan:12,rowspan:1,w(date(pv("period")),333pt)), table.cell(x:0,y:2,colspan:1,rowspan:6,text("项\n目\n主持\n人")),
table.cell(x:1,y:2,colspan:1,rowspan:1,lo(28pt,text("姓名"))), table.cell(x:2,y:2,colspan:4,rowspan:1,w(leader,86pt)),
table.cell(x:6,y:2,colspan:2,rowspan:1,text("性别")), table.cell(x:8,y:2,colspan:1,rowspan:1,w(val("host",0),31pt)),
table.cell(x:9,y:2,colspan:2,rowspan:1,text("出生\n年月")), table.cell(x:11,y:2,colspan:3,rowspan:1,w(val("host",1),74.5pt)),
table.cell(x:1,y:3,colspan:4,rowspan:1,lo(44pt,text("专业技术职务\n/行政职务"))), table.cell(x:5,y:3,colspan:3,rowspan:1,w(dual(val("host",2),val("host",3)),101pt)),
table.cell(x:8,y:3,colspan:3,rowspan:1,text("最终学位\n/毕业院校")), table.cell(x:11,y:3,colspan:3,rowspan:1,w(dual(val("host",4),val("host",5)),74.5pt)),
table.cell(x:1,y:4,colspan:1,rowspan:3,text("所在学校")), table.cell(x:2,y:4,colspan:3,rowspan:2,text("学校名称")),
table.cell(x:5,y:4,colspan:3,rowspan:2,w(school,101pt)), table.cell(x:8,y:4,colspan:3,rowspan:1,lo(22pt,text("邮政编码"))),
table.cell(x:11,y:4,colspan:3,rowspan:1,w(val("host",6),74.5pt)), table.cell(x:8,y:5,colspan:3,rowspan:1,lo(22pt,text("电话"))),
table.cell(x:11,y:5,colspan:3,rowspan:1,w(val("host",7),74.5pt)), table.cell(x:2,y:6,colspan:3,rowspan:1,lo(30pt,text("电子邮箱"))),
table.cell(x:5,y:6,colspan:9,rowspan:1,w(val("host",8),269pt)), table.cell(x:1,y:7,colspan:1,rowspan:1,lo(70pt,text("主要教学\n工作简历"))),
table.cell(x:2,y:7,colspan:12,rowspan:1,w(pv("experience"),333pt)))
    let p=list("past");let nr=if p.len()==0 {5} else {p.len()}
    let caps=([时 间],[项目名称],[颁发部门],[获奖等次],[名次])
    table(columns:(32pt,68.5pt,60pt,108pt,67pt,64pt,33.5pt),stroke:.55pt,inset:3pt,align:center+horizon,
      ..(if nr<=5 {(table.cell(rowspan:nr+1,[项#linebreak()目#linebreak()主#linebreak()持#linebreak()人]),table.cell(rowspan:nr+1,[主要教学#linebreak()改革和#linebreak()研究成果]),..caps)} else {(table.header(repeat:true,[项目主持人],[主要教学改革和研究成果],..caps),)}),
      ..range(nr).map(i=>{let x=p.at(i,default:());(..(if nr<=5 {()} else {([],[],)}),..(lo(14pt,w(nth(x,0),53pt)),w(nth(x,1),101pt),w(nth(x,2),60pt),w(nth(x,3),57pt),w(nth(x,4),27pt)).map(col=>table.cell(breakable:false,col)))}).flatten())
    let rows=list("members");let filled=calc.max(team.len(),rows.len());let m=if filled==0 {7} else {filled}
    let labels=([姓名],[出生#linebreak()年月],[职称],[工作单位],[分工])
    table(columns:(32pt,68.5pt,49pt,43pt,79pt,95.5pt,66pt),stroke:.55pt,inset:3pt,align:center+horizon,
      ..(if filled==0 {(table.cell(rowspan:m+1,[项#linebreak()目#linebreak()组]),table.cell(rowspan:m+1,[主要成员]),..labels)} else {(table.header(repeat:true,[项目组],[主要成员],..labels),)}),
      ..range(m).map(i=>{let a=team.at(i,default:(:));let x=rows.at(i,default:());(..(if filled==0 {()} else {([],[],)}),..(lo(16pt,w(a.at("name",default:""),40pt)),w(nth(x,0),36pt),
        w(nth(x,1),71pt),w(if nth(x,2)=="" {institution(a)} else {nth(x,2)},86pt),w(nth(x,3),57pt)).map(col=>table.cell(breakable:false,col)))}).flatten())
  }
  v(12pt);h1([二、立项依据：（项目的意义、现状分析）]);v(7pt)
  frame({slots.body;if slots.at("bibliography",default:none) not in (none,[]) {render-bib(slots.bibliography)};context {let height=measure(block(width:410pt,slots.body)).height;if height < 457pt {v(457pt - height,weak:true)}}})
  for (i,(label,key,m)) in (([1.具体改革内容、改革目标和拟解决的关键问题],"reform",537pt),
    ([2.实施方案、实施方法、具体实施计划（含年度进展情况）及可行性分析],"method",550pt),
    ([3.项目预期的成果和效果（包括成果形式、实施范围、受益学生数等）],"effect",550pt),
    ([4.本项目的特色与创新之处],"innovation",550pt),
    ([1.与本项目有关的教学改革工作积累和已取得的教学改革工作成绩（成绩须注明时间、颁发部门、获奖等次、名次等详细信息）],"record",538pt),
    ([2.学校已具备的教学改革基础和环境，学校对项目的支持情况（含有关政策、经费及其使用管理机制、保障条件等，可附有关文件），尚缺少的条件和拟解决的途径。],"support",550pt),
    ([3.申请者和项目组成员所承担的教学改革和科研项目情况（注明承担项目立项时间、立项单位、参与名次及承担的主要工作）],"projects",550pt)).enumerate() {
    br();if i==0 {h1([三、项目实施方案及实施计划]);v(7pt)};if i==4 {h1([四、教学改革基础]);v(7pt)}
    frame({label;parbreak();let z=if blind and i>=4 {[]} else {slots.at(key,default:[])};z;gap(m,z)})
  }
  br();h1([五、经费预算]);v(8pt)
  {
    set par(leading:4pt,spacing:4pt)
    let x=list("budget");let n=if x.len()==0 {6} else {x.len()}
    table(columns:(143.5pt,102.5pt,187pt),stroke:.55pt,inset:3pt,align:center+horizon,
      table.header([支出科目（含配套经费）],[金额（元）],[计算根据及理由]),
      lo(29pt,[合 计]),w(val("total",0),94pt),w(val("total",1),179pt),
      ..range(n).map(i=>{let a=x.at(i,default:());(..(lo(27pt,w(str(i+1)+". "+nth(a,0),134pt)),w(nth(a,1),94pt),w(nth(a,2),179pt)).map(col=>table.cell(breakable:false,col)))}).flatten())
  }
  if not blind {
    v(17pt);h1([六、学校推荐意见]);v(8pt)
    frame(block(height:150pt,breakable:false,{v(81pt);pad(left:228pt)[校长签名：#linebreak()公 章：#linebreak()　年 月 日]}))
    br();h1([七、省教育厅组织专家组评审意见]);v(7pt)
    frame(block(height:233pt,breakable:false,{v(169pt);pad(left:170pt)[专家组负责人签字：#linebreak()　年 月 日]}))
    v(13pt);h1([八、省教育厅审批意见]);v(7pt)
    frame(block(height:241pt,breakable:false,{v(173pt);pad(left:170pt)[公 章：#linebreak()年 月 日]}))
  }
}
