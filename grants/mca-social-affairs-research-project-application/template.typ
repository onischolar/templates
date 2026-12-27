#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show std.heading: set text(size:10.5pt)
  let b=meta.is_blind
  let a=if b {()} else {meta.authors}
  let lead=a.at(0,default:(:))
  let who(x)=x.at("name",default:"")
  let aff(x)=x.at("affiliation_list",default:()).map(y=>y.name).join("；")
  let p(k)={let v=meta.at(k,default:"");if b or v==none {""}else{v}}
  let part(s)=s.replace("｜","|").split("|")
  let rows(s)=s.split("\n").filter(x=>x!="").map(part)
  let at(s,i)=s.at(i,default:"")
  let w(s,width)=context {
    for m in (if s==none {""}else{str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let x=m.text
      if x.match(regex("^[!-~]+$"))==none or measure(text(x)).width<=width {text(x)}
      else {let l="";for c in x.clusters(){if l!="" and measure(text(l+c)).width>width {text(l);linebreak();l=c}else{l+=c}};text(l)}
    }
  }
  let td(n,x)=table.cell(colspan:n,x)
  let hc(v,x)=grid(columns:(0pt,1fr),align:horizon,box(height:v),x)
  let br()=pagebreak(weak:true)
  let s(k)=slots.at(k,default:[])
  let unit=if p("unit")!=""{p("unit")}else{aff(lead)}
  let footer=context {pad(left:171pt,text(font:latin-serif,size:10pt,str(counter(page).get().first())))}
  set document(title:meta.title,author:a.map(who))
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:20.5pt,spacing:20.5pt)
  set page(paper:"a4",margin:(left:55.5pt,right:55.5pt,top:72.5pt,bottom:70pt),footer:footer,footer-descent:11pt)
  let cover(f)={
    set par(leading:7pt,spacing:7pt)
    pad(left:34.5pt,text(font:zh-sans,size:16pt)[附件 1])
    v(136pt*f);align(center,text(font:zh-serif,weight:"bold",size:18pt)[民政部社会事务司研究课题申报书])
    v(53pt*f)
    pad(left:79pt,right:69pt,{
      set text(size:16pt)
      for (k,x) in (([课题名称：],meta.title),([负责人：],who(lead)),([工作单位：],unit)){
        grid(columns:(91pt,1fr),align:left+top,k,block(width:100%,above:0pt,below:0pt,if x=="" or x==none {v(16pt);line(length:16pt,stroke:.5pt)}else{w(x,244pt)}))
        v(41pt*f)
      }
    })
  }
  context {
    let fit(l:0.0,r:1.0,n:10)={let q=(l+r)/2;if n==0 {l}else if measure(block(width:484pt,cover(q))).height < 677pt {fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}}
    cover(fit())
  }
  br()
  let f=part(p("profile"));let c=part(p("contact"))
  {
    set par(leading:9.5pt,spacing:9.5pt)
    table(columns:(86pt,61pt,23.5pt,23pt,22.5pt,27pt,57pt,65pt,45pt,74pt),stroke:.65pt,inset:3.5pt,align:center+horizon,
      hc(55.5pt,[负责人姓名]),w(who(lead),51pt),[性#linebreak()别],w(at(f,0),15pt),[年#linebreak()龄],w(at(f,1),18pt),[学历/学位],w(at(f,2),55pt),[职称/职#linebreak()务],w(at(f,3),64pt))
    table(columns:(86pt,214pt,65pt,119pt),stroke:.65pt,inset:3.5pt,align:center+horizon,
      hc(24.5pt,[工作单位]),w(unit,201pt),[研究领域],w(at(f,4),108pt),
      hc(24.5pt,[联系电话]),w(at(c,0),201pt),[传　真],w(at(c,1),108pt),
      hc(24.5pt,[电子信箱]),w(at(c,2),201pt),[手　机],w(at(c,3),108pt),
      hc(24.5pt,[通讯地址]),w(at(c,4),201pt),[邮政编码],w(at(c,5),108pt))
  }
  let aa=a.slice(calc.min(a.len(),1));let pp=rows(p("team"));let total=if aa.len()==0{9}else{aa.len()}
  let vc(x,gap:9pt)={
    set par(leading:gap,spacing:gap);for (i,y) in x.enumerate(){if i>0 {linebreak()};text(y)}
  }
  let vertical(x)=vc(x.clusters(),gap:1.5pt)
  let cc=(40pt,46pt,31pt,27pt,99pt,57pt,49.5pt,134.5pt)
  block(width:100%,above:0pt,below:0pt,breakable:aa.len()>0,{
    set par(leading:5pt,spacing:5pt)
    table(columns:cc,stroke:.65pt,inset:3.5pt,align:center+horizon,
      table.header(repeat:true,[],hc(55.5pt,[姓名]),[性#linebreak()别],[年#linebreak()龄],[职务/职称],[研究领域],[学历/学#linebreak()位],[工 作 单 位]),
      ..range(total).map(i=>{let u=aa.at(i,default:(:));let v=pp.at(i,default:())
        (if i==0 {table.cell(rowspan:total,vertical("课题组成员"))}else{none},hc(22pt,w(who(u),38pt)),table.cell(breakable:false,w(at(v,0),23pt)),table.cell(breakable:false,w(at(v,1),19pt)),w(at(v,2),88pt),w(at(v,3),48pt),w(at(v,4),40pt),w(aff(u),125pt))
          .filter(x=>x!=none)
      }).flatten())
  })
  let cell(title,c,min,gap:5pt,writing:true)={
    let content=context {let z=measure(block(width:434pt,c)).height;c;if z < min {v(min - z)}}
    table(columns:(40pt,444pt),stroke:.65pt,align:center+horizon,inset:5pt,
      vc(title,gap:gap),if writing {table.cell(align:left+top,content)} else {align(left,content)})
  }
  cell(("课题","组成","员主","要研","究成","果"),if b {[]}else{s("team_results")},136pt)
  cell(("课题","研究","的基","本思","路、","研究","方法","及研","究框","架"),{s("body");if slots.at("bibliography",default:none) not in (none,[]) {render-bib(slots.bibliography)}},153pt)
  cell(("完成","课题","研究","的条","件和","保障"),{
    [包括但不限于：1.课题负责人的学术简历；2.课题负责人和课题组成员前期相关科研成果的社会评价（引用、转载、获奖及被采纳情况）；3.完成本课题研究的时间保证、资料基础等科研条件。]
    if not b {parbreak();s("conditions")}
  },121pt)
  cell(("课题","实施","步骤","和时","间安","排"),s("schedule"),178pt)
  let bb=rows(p("expense"))
  let bcols=(40pt,35pt,107pt,226pt,76pt)
  table(columns:bcols,stroke:.65pt,inset:3.5pt,align:center+horizon,
    table.header(repeat:true,[],hc(55.5pt,[序号]),[经 费 开 支 科 目],[经　　费　　预　　算],[金 额#linebreak()（ 元 ）]),
    ..([资料费],[调研差旅费],[会议费],[印刷费],[劳务费],[其他]).enumerate().map(((i,label))=>{
      let y=bb.at(i,default:());(if i==0 {table.cell(rowspan:7,vc(("经费","预算")))}else{none},hc(24.5pt,str(i+1)),label,align(left,w(at(y,0),214pt)),w(at(y,1),64pt)).filter(x=>x!=none)
    }).flatten(),
    td(2,hc(55.5pt,[以上科目#linebreak()预算经费合计])),td(2,[#w(p("total"),220pt) 万]))
  if not b {
    let sign(label,txt,min,seal:false)=block(width:100%,breakable:false,above:0pt,below:0pt,cell(label,{txt;v(min);align(right,pad(right:107pt,[负责人签字：]));v(18pt);align(right,pad(right:107pt,[年　 月　 日]));if seal {align(right,pad(right:60pt,[(公章)]))}},min+40pt,gap:20.5pt,writing:false))
    sign(("课题","负责","人承","诺"),[我承诺本申报书填写内容真实准确。如获准立项，我将遵守民政部有关课题管理的规定和要求，积极带领课题组成员认真开展研究工作，力求研究质量，恪守学术道德，按时完成课题。若填报失实或违反规定，本人将承担责任。],54pt)
    sign(("课题","负责","人所","在单","位意","见"),[同意申报],70pt,seal:true)
    br()
    sign(("课题","组织","单位","意见"),[（此栏由组织课题的民政部相关司局、单位填写）],89pt,seal:true)
  }
}
