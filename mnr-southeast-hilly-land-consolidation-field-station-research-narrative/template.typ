#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let blind=meta.at("is_blind",default:false)
  let people=if blind {()} else {meta.at("authors",default:())}
  let s(k)=slots.at(k,default:[])
  let title=meta.at("project_title",default:"")
  let black=latin-serif.slice(0,2)+zh-sans
  let fang=zh-fangsong
  set document(title:if title!="" {title} else {meta.at("title",default:"")},author:())
  set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),numbering:none)
  set text(font:fang,size:14pt,lang:"zh",top-edge:14pt,bottom-edge:0pt,overhang:false)
  set par(leading:11.7pt,spacing:11.7pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(font:black,size:15pt,top-edge:15pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let sec=(
    ([二、立项依据],[（包括研究目的和意义、国内外研究现状、存在问题及发展趋势等内容，附主要参考文献）],"body",401.4pt,648.45pt,7.05pt,.75pt),
    ([三、研发内容及主要创新点],[（包括预期目标、主要研究内容、拟解决的关键问题、技术难点和具有特色的创新点、可行性分析等内容）],"innovation",401.4pt,648.5pt,7.05pt,.75pt),
    ([四、研发方案和技术路线],[（包括课题研究的主要方法步骤，细化实验方案、研究技术路线、总体进度安排、预期成果等内容）],"research-plan",401.4pt,655.55pt,7.05pt,.75pt),
    ([五、预期效益和应用前景分析],[（包括完成后的经济、社会效益分析；转化应用的可能性、应用方向及应用前景、趋势分析等内容）],"expected-benefits",401.4pt,655.55pt,7.05pt,.75pt),
    ([六、现有研发基础和已具备的条件],[（申请人的工作基础和主要学术成就）],"research-foundation",415.45pt,655.55pt,0pt,.5pt),
  )
  let lab(it)=text(font:black,size:15pt,top-edge:15pt,bottom-edge:0pt,it)
  for (i,(h,p,k,w,rh,x,border)) in sec.enumerate() {
    if i>0 {pagebreak(weak:true)}
    v(9.25pt)
    block(width:100%,above:0pt,below:0pt,sticky:true,lab(h))
    v(8.05pt)
    context {
      let inside=[
        #block(above:0pt,below:11.7pt,sticky:true,par(first-line-indent:(amount:7pt,all:true),leading:11.7pt,spacing:11.7pt,justify:false,p))
        #s(k)
        #if i==0 and (slots.at("bibliography", default: none) not in (none, [], [ ])) {render-bib(s("bibliography"))}
      ]
      let hh=measure(block(width:w - 10.8pt,inside)).height+15pt
      let grow=hh > rh or (i==0 and query(footnote).len()>0)
      pad(left:x,right:if x==0pt {-.17pt} else {7.05pt},block(width:w,height:if grow {auto} else {rh},breakable:grow,above:0pt,below:0pt,stroke:border,
        inset:(left:5.4pt,right:5.4pt,top:7pt,bottom:8pt),inside))
    }
  }
  pagebreak(weak:true)
  set page(width:841.9pt,height:595.3pt,margin:(left:72pt,right:72pt,top:90pt,bottom:90pt),numbering:none)
  v(9.25pt)
  block(width:100%,above:0pt,below:0pt,sticky:true,lab([九、项目组成员]))
  v(8.05pt)
  let pick(a,k)={
    let x=a.at(k,default:"")
    if x==none {""} else {str(x)}
  }
  let data(a,i,k,raw)={
    let field=meta.at("member"+str(i)+"_"+k,default:"")
    if field!="" {field} else {pick(a,raw)}
  }
  let row(a,i)=(
    pick(a,"name"),"",
    data(a,i,"degree","degree"),
    data(a,i,"rank","position"),
    data(a,i,"discipline","discipline"),
    data(a,i,"task","project_task"),
    a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(v=>v!="").dedup().join("；"),
    "",
  )
  let wrap(x,w)=if x==none {""} else {
    str(x).replace(regex("[A-Za-z0-9_]{5,}"),m=>{
      if measure(text(size:14pt,m.text)).width>w {
        m.text.clusters().join("\u{200b}")
      } else {m.text}
    })
  }
  let rows=people.enumerate().map(((i,a))=>row(a,i+1))
  let pads=range(calc.max(0,5 - rows.len())).map(_=>("","","","","","","",""))
  let grid-width=(65.95pt,138.7pt,66.05pt,66pt,95.4pt,106.25pt,93.05pt,66pt)
  context {
    let live=rows.map(rr=>rr.zip(grid-width).map(((val,w))=>wrap(val,w - 10pt)))+pads
    let heights=live.map(rr=>rr.zip(grid-width).map(((val,w))=>{
      measure(block(width:w - 10pt,par(leading:7pt,spacing:7pt,justify:false,text(size:14pt,top-edge:14pt,if val==none {""} else {val})))).height + 9pt
    }).fold(34.1pt,calc.max))
    let th(v)=text(size:14pt,top-edge:14pt,weight:"bold",stroke:.15pt,v)
    pad(left:.35pt,right:.15pt,table(columns:grid-width,rows:(33.55pt,)+heights,stroke:.5pt,inset:(x:5pt,y:4pt),align:center+horizon,
      table.header(repeat:true,..("姓名","身份证号码","学位","职称","专业","在项目中分工","所在单位","签字").map(th)),
      ..live.flatten()))
  }
}
