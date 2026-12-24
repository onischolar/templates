#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let b=meta.is_blind
  let teamlist=if b{()}else{meta.authors}
  let n(a)=a.at("name",default:"")
  let lead=teamlist.at(0,default:(:))
  let p(k)={let x=meta.at(k,default:"");if b or x==none{""}else{str(x)}}
  let details=p("team").replace("｜","|").replace("；",";").split(";").map(x=>x.split("|"))
  let s(k)=slots.at(k,default:[])
  let safe(x,w)=context {
    let z=if x==none {""}else{str(x)};for m in z.matches(regex("[!-~]+|[^!-~]+")){
      let v=m.text
      if v.match(regex("^[!-~]+$"))==none or measure(text(v)).width<=w {text(v)}
      else{let t="";for c in v.clusters(){if t!="" and measure(text(t+c)).width>w {text(t);linebreak();t=c}else{t+=c}};text(t)}
    }
  }
  let coverline(k,x)=grid(columns:(112pt,1fr),align:horizon,k,if x=="" {box(width:280pt,height:.5pt,fill:black)}else{block(width:280pt,above:0pt,below:0pt,stroke:(bottom:.45pt),safe(x,275pt))})
  set document(title:meta.title,author:teamlist.map(n))
  set page(paper:"a4",margin:70.9pt)
  set text(font:zh-fangsong,size:16pt,lang:"zh",top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:19pt,spacing:19pt)
  let cover(q)={
    [附件]
    v(172pt*q)
    align(center,text(font:zh-sans,size:24pt)[2026年北京师范大学])
    v(19pt*q)
    align(center,text(font:zh-sans,size:24pt)[共青团研究课题成果报告])
    v(67pt*q)
    pad(left:21pt,text(font:zh-serif,coverline([课题名称：],meta.title)))
    v(41pt*q)
    pad(left:21pt,text(font:zh-serif,coverline([负责人姓名：],n(lead))))
    v(166pt*q)
    align(center,text(size:14pt)[校团委青年发展研究中心])
    v(10pt*q)
    align(center,text(size:14pt)[2026年10月])
  }
  context {
    let fit(l:0.0,r:1.0,n:8)={let q=(l+r)/2;if n==0{l}else if measure(block(width:453pt,cover(q))).height < 690pt{fit(l:q,r:r,n:n - 1)}else{fit(l:l,r:q,n:n - 1)}}
    cover(fit())
  }
  pagebreak(weak:true)
  set page(footer-descent:23pt,footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display("1"))))
  set text(font:zh-serif,size:12pt)
  set par(leading:8pt,spacing:8pt)
  let mincell(h,x)=grid(columns:(0pt,1fr),align:horizon,box(height:h),x)
  let c3(x)=table.cell(colspan:3,x)
  table(columns:(86.7pt,142pt,94pt,1fr),stroke:.5pt,inset:(x:5.4pt,y:4pt),align:center+horizon,
    mincell(28.8pt,[课题名称]),c3(safe(meta.title,351pt)),
    mincell(28.8pt,[负责人姓名]),safe(n(lead),130pt),[重点/支持课题],safe(p("kind"),114pt),
    mincell(28.8pt,[联系电话]),safe(p("phone"),130pt),[E-mail],safe(p("mail"),114pt))
  v(39pt)
  let tablehead=table.header(c3(mincell(26pt,[课题组成员（包括负责人）])),mincell(26pt,[姓　名]),[学部院系、职务或本硕博年级],[在本课题组承担的研究任务])
  let cells(a,i)={
    let u=a.at("affiliation_list",default:()).map(e=>e.name).join("；")
    let d=details.at(i,default:())
    let j=d.at(0,default:"")
    (mincell(26pt,safe(n(a),125pt)),safe(if j=="" {u}else if u==""{j}else{u+"、"+j},147pt),safe(d.at(1,default:""),145pt))
  }
  table(columns:(138.5pt,158.3pt,1fr),stroke:.5pt,inset:(x:5.4pt,y:4pt),align:center+horizon,tablehead,
    ..range(calc.max(5,teamlist.len())).map(i=>cells(teamlist.at(i,default:(:)),i)).flatten())
  pagebreak(weak:true)
  align(center,text(font:zh-fangsong,size:18pt,weight:"bold")[说　明])
  v(34pt)
  {
    set text(font:zh-fangsong,size:16pt)
    set par(first-line-indent:(amount:21pt,all:true),leading:19pt,spacing:19pt)
    par([课题成果报告/学术论文的格式要求为：])
    par([正文标题：一级标题为小三黑体，加粗左起；二级标题为四号黑体字，不加粗左起；三级标题为小四号黑体字，不加粗左起；三级标题序号排列（以“一”为例）：“一”（一级标题用，顶格）；“（一）”(二级标题用，顶格)；“1”（三级标题用，顶格）；])
    par([正文部分：小四号宋体字；字符间距为标准；行距设置为全文行距1.5倍；段落设置首行缩进。])
  }
  if s("body")!=[] {
    pagebreak(weak:true)
    set par(leading:11.4pt,spacing:11.4pt,first-line-indent:(amount:2em,all:true),justify:true)
    set heading(numbering:(..nums)=>{
      let a=nums.pos();let n=a.last()
      if a.len()==1{numbering("一",n)}else if a.len()==2{numbering("（一）",n)}else if a.len()==3{str(n)}else{numbering("（1）",n)}
    })
    show heading: hd=>{
      let d=hd.level
      block(sticky:true,above:12pt,below:7pt,{
        set par(first-line-indent:0pt)
        context text(font:zh-sans,size:(16pt,14pt,12pt,12pt).at(calc.min(d,4)-1),weight:if d==1{"bold"}else{"regular"},[
          #if hd.numbering!=none {counter(heading).display(hd.numbering);h(0.7em)}#hd.body
        ])
      })
    }
    s("body")
    s("appendix")
    if slots.bibliography not in (none,[],[ ]) {render-bib(slots.bibliography)}
  }
}
