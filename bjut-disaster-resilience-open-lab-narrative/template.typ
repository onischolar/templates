#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let s(k)=slots.at(k,default:[])
  let named=not meta.is_blind
  let people=if named {meta.authors} else {()}
  let l=latin-serif.slice(0,2)
  let song=l+zh-serif
  let black=l+zh-sans
  let fang=l+zh-fangsong
  let rawline(t)=block(above:0pt,below:0pt,t)
  let fixed(f,n,c)=text(font:f,size:n,top-edge:n,bottom-edge:0pt,c)
  let folio=align(top+center,rawline({
    v(11.51pt)
    fixed(l,9pt,context counter(page).display("1"))
  }))
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:77.2pt,right:77.08pt,top:72.5pt,bottom:72pt),
    header:none,footer:folio,footer-descent:0pt,numbering:none)
  set text(font:fang,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set par(leading:19.2pt,spacing:19.2pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set block(sticky:true)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt,bottom-edge:0pt)
  set table(align:left+top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let cell(ink,min,up:10.7pt,down:8pt)=table.cell(align:left+top,breakable:true,inset:(x:5.45pt,top:up,bottom:down),context{
    let h0=measure(block(width:430.1pt,above:0pt,below:0pt,ink)).height
    rawline(ink)
    if h0 < min - up - down {
      let room = min - up - down - h0
      let lines = calc.floor(room / 31.2pt)
      for _ in range(lines) {
        block(width:1pt,height:31.2pt,above:0pt,below:0pt)
      }
      let rest = room - 31.2pt * lines
      if rest > 0pt { block(width:1pt,height:rest,above:0pt,below:0pt) }
    }
  })
  let gridbox(..c)=rawline(table(columns:(1fr,),stroke:1pt,..c))
  let sect(title,font,n,y)={
    v(y)
    rawline(pad(left:12.75pt,fixed(font,n,title)))
  }
  sect([二、立项依据],black,16pt,7.95pt)
  v(17.65pt)
  rawline(pad(left:12.75pt,move(dx:5.25pt,fixed(song,10.5pt,[（包括项目的意义、国内外研究现状分析并附主要参考文献及出处）]))))
  v(10.30pt)
  gridbox(cell({
    s("basis")
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      heading([主要参考文献])
      render-bib(slots.bibliography,size:10.5pt,leading:5.1pt,entry-spacing:5.1pt)
    }
  },615.1pt))
  block(above:0pt,below:0pt,sticky:true,{
    sect([三、研究内容及方法],song,10.5pt,10.4pt)
    v(10.3pt)
  })
  let points=(
    ("goals",[1．研究目标：],298.4pt),
    ("questions",[2．拟解决的关键问题：],422.2pt),
    ("methods",[3．拟采取的研究方法、技术路线、实验方案及可行性分析：],712pt),
    ("schedule",[4．研究工作的进度安排：],219.4pt),
    ("innovation",[5．本项目的特色与创新之处：],203.8pt),
    ("outcomes",[6．预期的研究成果和考核指标：],297.4pt),
  )
  gridbox(cell(s("body"),630.1pt),..points.map(p=>cell({
    block(above:0pt,below:0pt,sticky:true,fixed(fang,12pt,p.at(1)))
    context if measure(block(width:430.1pt,above:0pt,below:0pt,s(p.at(0)))).height>.1pt {
      v(19.2pt,weak:true);rawline(s(p.at(0)))
    }
  },p.at(2))))
  let foundations={
    set text(font:song,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    set par(leading:20.7pt,spacing:20.7pt,first-line-indent:0pt)
    rawline([#h(15.75pt)申请人及项目组主要成员与本项目有关的研究工作积累和已取得的研究工作成绩（包括成#linebreak()果名称、完成时间和获奖情况）。])
    if people.len()>0 {
      v(20.7pt,weak:true)
      for a in people {
        let units=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x!="").dedup()
        rawline([#a.name#if units.len()>0 { [（#units.join("；")）] }])
        v(20.7pt,weak:true)
      }
    }
    s("foundation")
  }
  context {
    let h0 = measure(block(width:430.1pt,above:0pt,below:0pt,foundations)).height
    block(above:0pt,below:0pt,breakable:h0 > 630pt,{
      v(1pt,weak:true)
      block(above:0pt,below:0pt,sticky:true,{
        sect([四、研究基础],song,10.5pt,10.4pt)
        v(10.3pt)
      })
      gridbox(cell(foundations,313pt,up:11.4pt))
    })
  }
}
