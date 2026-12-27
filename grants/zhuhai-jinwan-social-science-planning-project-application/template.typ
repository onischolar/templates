#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show std.heading: set text(size:10.5pt)
  let blind=meta.is_blind
  let get(k)={let v=meta.at(k,default:"");if v==none {""} else {v}}
  let pri(k)=if blind {""} else {get(k)}
  let cols(s)=s.replace("｜","|").split("|")
  let at(r,i)=r.at(i,default:"")
  let people=if blind {()} else {meta.authors}
  let boss=people.at(0,default:(:))
  let team=people.slice(calc.min(1,people.len()))
  let name(a)=a.at("name",default:"")
  let aff(a)=a.at("affiliation_list",default:()).map(u=>u.name).join("；")
  let unit=if pri("unit")=="" {aff(boss)} else {pri("unit")}
  let br()=pagebreak(weak:true)
  let ck(k,v)=if k==v {[☑]} else {[□]}
  let td(n,c)=table.cell(colspan:n,c)
  let hc(h,c)=grid(columns:(0pt,1fr),align:horizon,box(height:h),c)
  let vc(s,gap:0pt)={
    set par(leading:gap,spacing:gap)
    for (i,c) in s.clusters().enumerate(){if i>0 {linebreak()};text(c)}
  }
  let w(s,width)=context {
    for m in (if s==none {""} else {str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let t=m.text
      if t.match(regex("^[!-~]+$"))==none or measure(text(t)).width <= width {text(t)} else {
        let o="";for c in t.clusters() {if o!="" and measure(text(o+c)).width>width {text(o);linebreak();o=c}else{o+=c}};text(o)
      }
    }
  }
  set document(title:meta.title,author:people.map(name))
  set page(paper:"a4",margin:(top:76pt,bottom:76pt,left:65pt,right:78pt),footer:context {
    let n=counter(page).get().first() - 2
    if n>0 {pad(x:33pt,align(if calc.rem(n,2)==1 {right} else {left},text(size:14pt)[— #n —]))}
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:10pt,spacing:10pt)
  let rs=get("research");let os=get("outcome")
  let rs-show(cover:false)=if cover {[#ck(rs,"applied")应用对策研究　#ck(rs,"theory")基础理论研究]} else {[#ck(rs,"theory")基础理论研究　　 #ck(rs,"applied")应用对策研究]}
  let os-show=[#ck(os,"book")专著　 #ck(os,"article")论文　 #ck(os,"report")调研报告]
  let cv(f)=pad(left:25pt,right:-5pt,{
    text(font:zh-sans,size:16pt)[附件 1];v(2pt)
    grid(columns:(54pt,63pt),rows:(32pt,),align:center+horizon,stroke:.55pt,text(size:12pt,weight:"bold")[登记号],[])
    v(138pt*f)
    align(center,text(font:zh-serif,weight:"bold",size:22pt)[金湾区 2026-2027 年度哲学社会科学规划])
    v(35pt*f);align(center,text(font:zh-serif,weight:"bold",size:22pt)[课题申报书]);v(105pt*f)
    {
      set text(font:zh-kai,size:18pt,weight:"bold",stroke:.25pt + black)
      for (lbl,c,u) in (([课 题 类 别],rs-show(cover:true),false),([课 题 名 称],w(meta.title,319pt),true),([成 果 形 式],os-show,false),([课题负责人],w(name(boss),319pt),true),([所 在 单 位],w(unit,319pt),true),([联 系 电 话],w(pri("tel"),319pt),true)) {
        grid(columns:(112pt,1fr),align:left+bottom,lbl,
          if u {block(width:100%,above:0pt,below:0pt,inset:(bottom:3pt),stroke:(bottom:.55pt),hc(17pt,c))}else{c})
        v(27pt*f)
      }
    }
    v(40pt*f);align(center,text(size:15pt,weight:"bold")[金湾区社会科学界联合会印制#linebreak()2026 年 4 月])
  })
  context {
    let seek(l:0.0,h:1.0,n:10)={let f=(l+h)/2;if n==0 {l} else if measure(block(width:452pt,cv(f))).height < 686pt {seek(l:f,h:h,n:n - 1)} else {seek(l:l,h:f,n:n - 1)}}
    cv(seek())
  }
  br()
  pad(left:25pt,right:25pt,{
    set text(font:zh-fangsong,size:15pt);set par(leading:16pt,spacing:16pt,first-line-indent:2em)
    if not blind {
      text(font:zh-fangsong)[申请人承诺：];parbreak()
      [我保证如实填写本申报书各项内容，如获准立项，我承诺以本申报书为有约束力的协议，遵守金湾区社会科学界联合会的有关规定，按计划认真开展研究工作，取得研究成果。金湾区社会科学界联合会有权使用本申报书所有的数据和资料。]
      parbreak();pad(left:188pt,[申请人（签章）：#linebreak()年　月　日])
      v(83pt)
    }
    text(font:zh-fangsong)[填写说明：];parbreak()
    [一、本申报书为获准立项的主要依据，申请人必须逐项认真如实填写；]
    parbreak();[二、封面登记号码框一栏申请人不填，其它项目由申请人用中文填写；]
    parbreak();[三、本申报书报送一式 3 份，于左侧装订，正反两面印制；]
    parbreak();[四、报送地址：金湾区办公中心 3 号楼 305 室。]
    parbreak();[联系人：张馨月；电话：7263958；]
    parbreak();[电子邮箱：#text("jwqwxcb@zhuhai.gov.cn")。]
  })
  br()
  let dir=cols(get("direction"));let o=cols(pri("leader"));let c=cols(pri("contact"))
  let opts=("公开出版","公开发表","提交相关部门应用","送交相关领导批阅")
  let yn(s)=if s=="yes" {[是]} else if s=="no" {[否]} else {[]}
  table(columns:(22pt,56pt,68pt,62pt,62pt,56pt,60pt,66pt),align:left+horizon,inset:4pt,stroke:.55pt,
    td(2,hc(23pt,[课题名称])),td(6,w(meta.title,365pt)),
    td(2,hc(23pt,[课题类型])),td(6,rs-show()),
    td(2,hc(23pt,[学科分类])),td(6,if get("discipline")=="" {[(请根据学科分类表填写)如：经济学（应用经济）-管理经济学]} else {w(get("discipline"),365pt)}),
    td(2,hc(23pt,[预期成果形式])),td(6,os-show),
    td(2,hc(25pt,[成果去向])),td(6,{for s in opts {ck(if dir.contains(s) {s} else {""},s);text(s);[　]}}),
    td(2,hc(23pt,[预计字数])),td(3,w(get("length"),180pt)),td(2,[预计完成时间]),if get("due")=="" {[年　月　日]} else {w(get("due"),58pt)},
    td(2,hc(23pt,[是否有配套资金])),td(3,yn(pri("match"))),td(2,[是否同意自筹经费]),yn(pri("self_finance")),
    td(2,hc(23pt,[单位联系人])),td(3,w(at(c,0),181pt)),td(2,[联系电话]),w(at(c,1),58pt),
    td(8,align(center,hc(24pt,text(size:11pt,weight:"bold")[课题负责人及课题组主要成员（一般不超过 5 人）简况]))),
    table.cell(rowspan:5,align:center+horizon,vc("课题负责人",gap:4pt)),hc(23pt,[姓名]),w(name(boss),60pt),[性别],w(at(o,0),54pt),[出生日期],td(2,if at(o,1)=="" {[年　月　日]}else{w(at(o,1),118pt)}),
    hc(23pt,[所在单位]),td(2,w(unit,122pt)),[行政职务],w(at(o,2),48pt),[专业职称],w(at(o,3),58pt),
    hc(23pt,[研究专长]),td(2,w(at(o,4),122pt)),[学历],w(at(o,5),48pt),[学位],w(at(o,6),58pt),
    hc(43pt,[联系电话]),td(3,{[办公电话：];w(at(o,7),120pt);linebreak();[手机：];w(at(o,8),145pt)}),[电子邮箱],td(2,w(at(o,9),118pt)),
    hc(23pt,[通讯地址]),td(4,w(at(o,10),240pt)),[邮政编码],w(at(o,11),58pt))
  let extra=pri("team").split("\n").filter(x=>x!="").map(cols)
  let count=if team.len()==0 {4} else {team.len()}
  let ds=(22pt,48pt,72pt,75pt,66pt,69pt,100pt)
  table(columns:ds,align:center+horizon,inset:4pt,stroke:.55pt,
    table.header(repeat:true,table.cell(inset:(x:0pt,y:3pt),text(size:9pt)[主要#linebreak()成员]),hc(25pt,[姓名]),[学历/学位],[研究专长],[所在单位],[专业职称],[承担任务]),
    ..range(count).map(i=>{
      let a=team.at(i,default:(:));let b=extra.at(i,default:())
      ([],hc(26pt,w(name(a),40pt)),w(at(b,0),64pt),w(at(b,1),67pt),w(aff(a),58pt),w(at(b,2),61pt),w(at(b,3),92pt))
    }).flatten())
  let form(s,c,h)=table(columns:(58pt,394pt),align:left+top,inset:6pt,stroke:.65pt,
    table.cell(align:center+horizon,text(size:15pt,weight:"bold",vc(s,gap:14pt))),
    table.cell(breakable:true,context{let k=measure(block(width:382pt,c)).height;c;if k < h {v(h - k)}}))
  br()
  form("选题设计论证",{
    set par(leading:19pt,spacing:19pt,first-line-indent:2em)
    [1.本课题国内外研究现状评述，选题意义和价值。];parbreak()
    [2.本课题研究的主要内容和重点难点，主要观点和创新之处，基本思路和方法。];parbreak()
    [3.课题负责人近年来的前期相关研究成果和主要参考文献（两类共限填 20 项）。]
    parbreak();v(8pt);slots.at("body",default:[]);if (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}
  },654pt)
  br()
  form("完成课题的条件和保证",{
    set par(leading:19pt,spacing:19pt,first-line-indent:2em)
    [1.本课题研究的实地调研方案、资料文献搜集整理方案、总体进度安排。];parbreak()
    [2.负责人和核心成员的具体任务分工。];parbreak()
    [3.主要阶段性成果和最终成果的名称、形式、字数、成果出版或发表、宣传推介的方式和计划。]
    parbreak();v(10pt);slots.at("conditions",default:[])
  },304pt)
  if not blind {
    v(9pt)
    let e=cols(pri("budget"))
    block(breakable:false,table(columns:(58pt,47pt,150pt,197pt),align:center+horizon,stroke:.55pt,inset:4pt,
      table.cell(rowspan:10,text(size:15pt,vc("经费预算",gap:9pt))),
      td(2,hc(22pt,text(size:14pt)[开支科目])),text(size:14pt)[金额（元）],
      td(2,hc(22pt,text(size:14pt)[总经费（含配套资金）])),w(at(e,0),187pt),
      ..("资料费","数据采集费","差旅费","会议费","设备费","专家咨询费","劳务费","印刷出版费").enumerate().map(((i,s))=>{
        (if i==0 {table.cell(rowspan:8,text(size:14pt)[其中])} else {none},hc(22pt,text(size:14pt,s)),w(at(e,i+1),187pt)).filter(x=>x!=none)
      }).flatten()))
    br()
    table(columns:(1fr,),align:left+top,stroke:.65pt,inset:5pt,
      {
        align(center,text(size:15pt,weight:"bold")[推荐人意见]);v(7pt)
        set par(first-line-indent:2em,leading:8pt,spacing:8pt)
        [如果申请人不具有副高级以上（含）专业技术职称（职务）或者博士学位的，则须由两名具有副高级专业技术职称（职务）的同行专家推荐。推荐意见要说明该课题取得预期成果的可能性，以及课题负责人和参加者的专业水平。]
      },
      {v(250pt);pad(left:28pt,[第一位推荐人姓名（签字）　　　　职称　　　　专长　　　　单位]);v(24pt)},
      {v(250pt);pad(left:28pt,[第二位推荐人姓名（签字）　　　　职称　　　　专长　　　　单位]);v(24pt)})
    br()
    table(columns:(92pt,360pt),align:(x,y)=>if x==0 {center+horizon} else {left+horizon},inset:5pt,stroke:.65pt,
      text(size:15pt)[申报人#linebreak()所在单位#linebreak()意见],
      {v(72pt);pad(left:95pt,text(size:12pt)[负责人签字：]);v(43pt);pad(left:95pt,text(size:12pt)[单位公章：]);v(42pt);pad(left:237pt,text(size:12pt)[年　月　日]);v(28pt)},
      text(size:15pt)[区社科联#linebreak()审批意见],
      {pad(left:10pt,text(size:15pt)[□同意立项；#linebreak()□不同意立项。]);v(105pt);pad(left:150pt,text(size:12pt)[负责人签字：]);v(44pt);pad(left:95pt,text(size:12pt)[单位公章：]);v(42pt);pad(left:245pt,text(size:12pt)[年　月　日]);v(31pt)})
  }
}
