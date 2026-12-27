#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let v0(k)=slots.at(k,default:[])
  let value(k)=meta.at(k,default:"")
  let title0=value("title")
  let cat=(major:"重点项目",general:"一般项目",youth:"青年项目",cultivation:"培育项目").at(value("project_category"),default:"")
  let kinds=(article:"论文",book:"专著",report:"研究报告",other:"其他")
  let cores=(yes:"是",no:"否",na:"不适用")
  let works=range(1,6).map(j=>{
    let prefix="work"+str(j)+"_"
    let name=value(prefix+"title")
    let kind=kinds.at(value(prefix+"kind"),default:"")
    let rank=value(prefix+"rank")
    let core=cores.at(value(prefix+"core"),default:"")
    (name,kind,rank,core)
  }).filter(w=>w.first()!="")
  set document(title:title0,author:())
  let folio=context place(top+left,dx:0pt,dy:781.4pt,
    block(width:595.28pt,align(center,text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt,counter(page).display("1")))))
  set page(paper:"a4",margin:(left:79.7pt,right:89.5pt,top:72.5pt,bottom:70pt),background:folio)
  set text(font:zh-fangsong,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:10pt,spacing:10pt,justify:false)
  set heading(numbering:none)
  show std.heading: set text(size:12pt)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let tab(wlabel,wval,l,v)={
    set text(font:latin-serif.slice(0,2)+zh-sans,size:10.5pt,top-edge:10.5pt)
    table(columns:(wlabel,wval),rows:(32.2pt,),stroke:.75pt,inset:(x:5pt,y:2pt),align:center+horizon,l,v)
  }
  pad(left:5.2pt,right:-4.7pt,grid(columns:(137.6pt,137.5pt,150.5pt),align:top,
    tab(54.3pt,83.3pt,[学科分类],value("discipline")),[],tab(63pt,87.5pt,[项目类别],cat)))
  v(9.8pt)
  block(width:100%,above:0pt,below:0pt,pad(left:85.1pt,text(font:latin-serif.slice(0,2)+zh-sans,size:14pt,top-edge:14pt)[云南省哲学社会科学规划年度项目论证活页]))
  v(18.1pt)
  block(above:0pt,below:0pt,sticky:true,pad(left:5.5pt,[
    #underline(offset:1.8pt,text(font:latin-serif.slice(0,2)+zh-sans,size:12pt,weight:"bold")[项目名称：])#title0
  ]))
  v(9.3pt)
  let keys=("topic-statement","rationale","body","innovation","outcomes","foundation","bibliography")
  let labels=("选题说明","选题依据","研究内容","创新之处","预期成果","研究基础","参考文献")
  let prompts=(
    [选题所研究的具体问题、研究视角和核心概念（300 字以内）。],
    [国内外相关研究的学术史梳理及研究进展（略写）；相对于已有研究特别是省社科规划已立项同类项目的独到学术价值、应用价值以及新进展。],
    [项目研究的主要目标、重点难点、整体框架、研究计划及其可行性等。（框架思路要列出提纲或目录）],
    [在学术观点、研究方法等方面的特色和创新。],
    [成果形式、宣传转化及预期学术价值和社会效益等。（略写）],
    [申请人前期相关代表性研究成果及其与本项目研究的学术递进关系。（略写）],
    [开展本项目研究的主要中外参考文献，不超过10项。（略写）],
  )
  let blank-lines=(
    prompts.at(0),
    [国内外相关研究的学术史梳理及研究进展（略写）；#linebreak()相对于已有研究特别是省社科规划已立项同类项目的独到学术#linebreak()价值、应用价值以及新进展。],
    [项目研究的主要目标、重点难点、整体框架、研究计划及其可#linebreak()行性等。（框架思路要列出提纲或目录）],
    prompts.at(3),prompts.at(4),
    [申请人前期相关代表性研究成果及其与本项目研究的学术递进#linebreak()关系。（略写）],
    prompts.at(6),
  )
  let blank-heights=(31.2pt,93.6pt,62.4pt,31.2pt,25.6pt,45.6pt,26pt)
  let note(lines)={
    set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
    set par(leading:4.5pt,spacing:4.5pt)
    grid(columns:(31.5pt,1fr),[说明：],[
      #for (i,line) in lines.enumerate() {
        text(str(i+1)+". "+line)
        if i + 1 < lines.len() {parbreak()}
      }
    ])
  }
  let instructions=(
    "《活页》上方的“学科分类”“项目类别”须与《申请书》封面“学科分类”“项目类别”一致。",
    "《活页》须进行严格的匿名处理，文字表述中不得出现任何可能透露申请人身份的信息，否则取消参评资格。",
    "前期相关代表性研究成果限报5项，只填成果名称、成果形式（如论文、专著、研究报告等）、作者排序、是否核心期刊等，不得填写作者姓名、单位、刊物或出版社名称、发表时间等。申请人承担的已结项或在研项目、与本项目无关的成果等不能作为前期成果填写。申请人的前期成果不列入参考文献。",
    "本表用A3纸双面印制、中缝装订，一般不超过8个A4版面。",
    "形式审查不合格的申报项目一律不纳入评审。",
  )
  context {
    let filled=keys.any(k=>measure(block(width:413pt,v0(k))).height > .1pt) or works.len() > 0 or slots.bib_entries.len() > 0
    block(width:100%,height:if filled {auto} else {481.3pt},breakable:filled,stroke:.5pt,
      inset:(left:5.5pt,right:6pt,top:5.9pt,bottom:10pt),above:0pt,below:0pt,{
      block(above:0pt,below:14.6pt,sticky:true,{
        set text(font:zh-serif)
        par(first-line-indent:(amount:21pt,all:true))[本表参照以下提纲撰写，突出目标导向、问题意识、学科视角，要求主题突出，逻辑清晰，层次分明，内容翔实，排版规范。除“研究基础”外，本表与《申请书》表二内容一致。《活页》论证字数不超过 7000 字。]
      })
      for (i,k) in keys.enumerate() {
        let label=text(weight:"bold",stroke:.13pt,str(i+1)+".["+labels.at(i)+"]")
        if filled {
          block(above:0pt,below:10pt,sticky:true,label)
          if k=="bibliography" {render-bib(v0(k))}
          else {v0(k)}
          if k=="foundation" and works.len() > 0 {
            for (j,(nm,kind,rank,core)) in works.enumerate() {
              block(above:0pt,below:10pt,[
                #(j+1). #nm #if kind!="" { [；形式：#kind] }
                #if rank!="" { [；排序：#rank] }
                #if core!="" { [；是否核心：#core] }
              ])
            }
          }
        } else {
          block(above:0pt,below:0pt,height:blank-heights.at(i),{
            set par(leading:if i==5 {8pt} else {19.2pt})
            par(hanging-indent:if i >= 2 {83.9pt} else {73.4pt})[#label #h(6pt) #blank-lines.at(i)]
          })
        }
      }
    })
    v(3pt)
    if filled {pad(left:5.5pt,note(instructions))}
    else {
      pad(left:5.5pt,note(instructions.slice(0,3)))
      pagebreak(weak:true)
      v(2.3pt)
      pad(left:37pt,{
        set text(font:zh-kai,size:10.5pt,top-edge:10.5pt)
        set par(leading:4.5pt,spacing:4.5pt)
        [4. #instructions.at(3)]
        parbreak()
        [5. #instructions.at(4)]
      })
    }
  }
}
