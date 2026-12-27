#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let val(k)=meta.at(k,default:"")
  let blind=meta.at("is_blind",default:false)
  let authors=if blind {()}else{meta.at("authors",default:())}
  set document(title:meta.title,author:())
  let footer=context align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))
  set page(paper:"a4",flipped:true,margin:(left:83.5pt,right:103.4pt,top:55pt,bottom:71pt),
    background:context place(top+left,dx:-10pt,dy:515pt,block(width:841.89pt,footer)))
  set text(font:zh-fangsong,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt,overhang:false)
  set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  v(8.5pt)
  block(height:43.6pt,above:0pt,below:0pt,pad(left:-11.4pt,text(font:latin-serif.slice(0,2)+zh-sans,size:16pt,top-edge:16pt)[二、课题主要研究人员]))
  let cols=(49.5pt,33.9pt,65pt,49.6pt,42.5pt,40.7pt,106.3pt,120.5pt,77.9pt,69.1pt)
  let heads=([姓 名],[性别],[出生年月],[职称],[学位],[专 业],[所属单位],[投入时间（月）],[课题分工],[本人签字])
  let data(i)={
    let a=authors.at(i - 1,default:(:))
    let nm=a.at("name",default:"")
    let org=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(v=>v!="").dedup().join("；")
    let field(k)=if blind or nm=="" {""}else{val("person"+str(i)+"_"+k)}
    (nm,[],[],field("position"),field("degree"),field("specialty"),org,field("months"),a.at("project_task",default:""),[])
  }
  context {
    let member-range=range(2,calc.max(3,authors.len()+1))
    let origins=(26.2pt,26pt,32.4pt,28pt,26pt,26.1pt,28.1pt)
    let need(data0,h)=calc.max(h,..cols.zip(data0).map(x=>measure(block(width:x.first() - 4pt,x.last())).height+8pt))
    let rows=member-range.map(i=>data(i))
    let fixed=32.6pt+40.5pt+need(data(1),28pt)+27.9pt+32.5pt+40.5pt
    let used=rows.enumerate().fold(fixed,(acc,pair)=>acc+need(pair.last(),origins.at(pair.first(),default:26.2pt)))
    for j in range(rows.len(),7) {
      let h=origins.at(j,default:26.2pt)
      if used+h <= 407pt {rows.push(data(j+2));used+=h}
    }
    show table:set block(above:0pt,below:0pt)
    table(columns:cols,rows:(32.6pt,40.5pt,need(data(1),28pt),27.9pt),
      align:center+horizon,stroke:.5pt,inset:(x:2pt,y:4pt),
      table.cell(colspan:10,align:left+horizon,text(weight:"bold",stroke:.15pt)[课题负责人]),
      ..heads,..data(1),..range(10).map(i=>[]))
    table(columns:cols,rows:(32.5pt,40.5pt,
      ..range(rows.len()).map(j=>need(rows.at(j),origins.at(j,default:26.2pt)))),
      align:center+horizon,stroke:.5pt,inset:(x:2pt,y:4pt),
      table.header(table.cell(colspan:10,align:left+horizon,text(weight:"bold",stroke:.15pt)[课题主要研究人员]),..heads),
      ..rows.flatten())
  }
  pagebreak(weak:true)
  set page(paper:"a4",flipped:false,margin:(left:75pt,right:75pt,top:71.25pt,bottom:88pt),
    background:context place(top+left,dy:774pt,block(width:595.28pt,footer)))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt)
  let titles=("三、立项背景和目的意义（限1500字)","四、国内外研究现状及发展趋势（限1500字）","五、主要研究内容、拟解决的主要科学问题、难点和创新点（限2000字）","六、年度目标及进度安排","七、技术路线和研究方案","八、预期成果及考核指标","九、研究基础和工作条件")
  let keys=("rationale","literature-review","body","schedule","methods","outcomes","foundation")
  let bot=(747.25pt,752.35pt,716.55pt,738.15pt,745.25pt,741.55pt,752.35pt)
  for i in range(7){
    if i>0 {pagebreak(weak:true)}
    v(4.8pt)
    let label=block(width:100%,above:0pt,below:0pt,text(font:latin-serif.slice(0,2)+zh-sans,size:16pt,top-edge:16pt,titles.at(i)))
    label
    v(13.4pt)
    context {
      let h=bot.at(i) - (if i==2 {127.45pt}else{105.45pt})
      let c={
        if i==5 {[（明确研究成果将实验室作为第一，还是第二署名单位）];let select=val("lab_credit");if select in ("first","second") {parbreak(); [#if select=="first" {[第一署名单位]}else{[第二署名单位]}]};v(6pt)}
        s(keys.at(i))
        if i==1 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {block(above:6pt,render-bib(s("bibliography")))}
      }
      let width=if i < 3 {445pt}else{437.9pt}
      let natural=measure(block(width:width - 12pt,c)).height+16pt
      let has-note(x)=if x.func()==footnote{true}else if x.has("children"){x.children.any(has-note)}else if x.has("body") and x.func() not in (text,raw){has-note(x.body)}else{false}
      let flowing=natural>h or has-note(c)
      pad(left:if i < 3 {0pt}else{3.6pt},block(width:width,height:if flowing {auto}else{h},breakable:flowing,stroke:.5pt,
        inset:(x:6pt,top:7pt,bottom:9pt),above:0pt,below:0pt,c))
    }
  }
}
